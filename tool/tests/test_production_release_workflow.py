"""The gates of production-release.yml (specs/008 contracts/release-pipeline.md).

The workflow runs only from main with store secrets, so its order and
fail-closed rules are pinned here, where every pull request sees them.
"""

import plistlib
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
WORKFLOW = (ROOT / ".github" / "workflows" / "production-release.yml").read_text(
    encoding="utf-8"
)


def job(name):
    match = re.search(rf"^  {name}:\n(.*?)(?=^  [a-z]+:\n|\Z)", WORKFLOW, re.M | re.S)
    assert match, name
    return match.group(1)


def steps(name):
    return re.findall(r"^      - name: (.+)$", job(name), re.M)


class ProductionReleaseWorkflowTest(unittest.TestCase):
    def test_runs_by_hand_from_main_only_and_never_twice_at_once(self):
        trigger = re.search(r"^on:\n(.*?)^\S", WORKFLOW, re.M | re.S).group(1)
        self.assertEqual(trigger.strip(), "workflow_dispatch:")
        self.assertIn("refs/heads/main", job("preflight"))
        self.assertIn("exit 1", job("preflight"))
        self.assertIn("group: production-release", WORKFLOW)
        self.assertIn("cancel-in-progress: false", WORKFLOW)

    def test_store_jobs_wait_for_the_preflight_and_the_environment(self):
        for name in ("android", "ios"):
            with self.subTest(job=name):
                self.assertIn("needs: preflight", job(name))
                self.assertIn("environment: production", job(name))
                self.assertIn(
                    "BUILD_NUMBER: ${{ needs.preflight.outputs.build_number }}",
                    job(name),
                )
        self.assertIn("vars.BUILD_OFFSET", job("preflight"))

    def test_nothing_reaches_a_store_before_every_gate(self):
        orders = {
            "android": [
                "Write and validate env/production.json",
                "Build the Production app bundle",
                "Upload Dart symbols to Crashlytics",
                "Scan the app bundle for secrets",
                "Audit permissions and bundled assets",
                "Keep the symbols",
                "Upload to the Play closed-testing track",
                "Write the release build record",
            ],
            "ios": [
                "Write and validate env/production.json",
                "Build the Production IPA",
                "Upload dSYMs and Dart symbols to Crashlytics",
                "Scan the IPA for secrets",
                "Audit permissions and bundled assets",
                "Keep the symbols",
                "Upload to TestFlight",
                "Write the release build record",
            ],
        }
        for name, expected in orders.items():
            with self.subTest(job=name):
                found = [step for step in steps(name) if step in expected]
                self.assertEqual(found, expected)

    def test_no_step_may_fail_quietly(self):
        self.assertNotIn("continue-on-error", WORKFLOW)
        self.assertNotIn("always()", WORKFLOW)
        self.assertNotIn("|| true", WORKFLOW)
        for name in ("android", "ios"):
            upload = re.search(
                r"- name: Upload (?:Dart symbols|dSYMs and Dart symbols).*?"
                r"(?=\n      - name:)",
                job(name),
                re.S,
            ).group(0)
            self.assertIn("set -euo pipefail", upload)
            self.assertIn("crashlytics:symbols:upload", upload)

    def test_builds_are_obfuscated_production_builds(self):
        for command in ("flutter build appbundle", "flutter build ipa"):
            with self.subTest(command=command):
                build = WORKFLOW[WORKFLOW.index(command):][:400]
                for flag in (
                    "--flavor production",
                    "-t lib/main_production.dart",
                    "--obfuscate",
                    "--split-debug-info=build/symbols",
                    '--build-number="$BUILD_NUMBER"',
                    "--dart-define-from-file=env/production.json",
                ):
                    self.assertIn(flag, build)

    def test_the_obfuscation_map_is_saved_and_kept(self):
        flag = (
            "--extra-gen-snapshot-options="
            '--save-obfuscation-map="$PWD/build/obfuscation/map.json"'
        )
        for name in ("android", "ios"):
            with self.subTest(job=name):
                body = job(name)
                self.assertIn(flag, body)
                self.assertIn("test -s build/obfuscation/map.json", body)
                kept = re.search(
                    r"- name: Keep the symbols.*?retention-days", body, re.S
                ).group(0)
                self.assertIn("build/obfuscation/map.json", kept)
        # It reverses the obfuscation: never inside what Crashlytics is given.
        self.assertNotIn("build/symbols/map.json", WORKFLOW)

    def test_every_action_is_pinned_by_commit(self):
        used = re.findall(r"uses:\s*(\S+)", WORKFLOW)
        self.assertTrue(used)
        for action in used:
            with self.subTest(action=action):
                self.assertRegex(action, r"@[0-9a-f]{40}$")

    def test_the_environment_file_is_never_kept(self):
        for artifact in re.findall(
            r"uses: actions/upload-artifact.*?retention-days", WORKFLOW, re.S
        ):
            self.assertNotIn("env/", artifact)
            self.assertIn("build/symbols", artifact)

    def test_export_options_match_the_signing_step(self):
        with open(ROOT / "ios" / "ExportOptions-production.plist", "rb") as stream:
            options = plistlib.load(stream)
        self.assertEqual(options["method"], "app-store")
        self.assertEqual(options["signingStyle"], "manual")
        self.assertIs(options["uploadSymbols"], True)
        self.assertEqual(options["teamID"], "$(APPLE_TEAM_ID)")
        profile = options["provisioningProfiles"]["com.onair.guest"]
        self.assertIn(f"PROFILE_NAME: {profile}\n", job("ios"))

    def test_production_release_builds_produce_dsyms(self):
        project = (ROOT / "ios" / "Runner.xcodeproj" / "project.pbxproj").read_text(
            encoding="utf-8"
        )
        configuration = re.search(
            r"A10000000000000000000004 /\* Release-production \*/ = \{.*?\n\t\t\};",
            project,
            re.S,
        ).group(0)
        self.assertIn('DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";', configuration)


if __name__ == "__main__":
    unittest.main()
