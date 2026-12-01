"""The inventory, Data safety and the privacy manifest say the same (008 T059)."""

import plistlib
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
SCRIPT = TOOL / "check_privacy_disclosures.py"

INVENTORY_HEAD = (
    "# Data Inventory\n\n## Data types\n\n"
    "| dataType | purpose | source | storedWhere | sentTo | linkedToGuest "
    "| optional | dataSafetyRef | privacyManifestRef |\n"
    "|---|---|---|---|---|---|---|---|---|\n"
)
SAFETY_HEAD = (
    "# Data Safety\n\n## Data collected and shared\n\n"
    "| dataType | inventory rows | collected | shared | ephemeral "
    "| required | purposes |\n"
    "|---|---|---|---|---|---|---|\n"
)


def row(
    name,
    safety,
    manifest,
    sent="OnAir backend",
    linked="yes",
    optional="no",
):
    cells = (
        name,
        "App functionality",
        "code",
        "backend",
        sent,
        linked,
        optional,
        safety,
        manifest,
    )
    return "| " + " | ".join(cells) + " |\n"


def safety_row(data_type, rows, required="Required", collected="Yes"):
    cells = (data_type, rows, collected, "No", "No", required, "App functionality")
    return "| " + " | ".join(cells) + " |\n"


ROWS = [
    row("Name", "Personal info / Name", "Name"),
    row(
        "Crash logs",
        "App info and performance / Crash logs",
        "CrashData",
        sent="Google Firebase",
        linked="no",
        optional="yes",
    ),
    row("Theme", "not collected", "not collected", sent="none", linked="no"),
]
SAFETY_ROWS = [
    safety_row("Personal info / Name", "Name"),
    safety_row("App info and performance / Crash logs", "Crash logs", "Optional"),
]


def collected_type(name, linked=True, tracking=False, purposes=("AppFunctionality",)):
    return {
        "NSPrivacyCollectedDataType": f"NSPrivacyCollectedDataType{name}",
        "NSPrivacyCollectedDataTypeLinked": linked,
        "NSPrivacyCollectedDataTypeTracking": tracking,
        "NSPrivacyCollectedDataTypePurposes": [
            f"NSPrivacyCollectedDataTypePurpose{purpose}" for purpose in purposes
        ],
    }


TYPES = [collected_type("Name"), collected_type("CrashData", linked=False)]


class DisclosureTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.directory = Path(directory.name)

    def check(self, rows=None, safety=None, types=None, manifest_extra=None):
        inventory = self.directory / "inventory.md"
        inventory.write_text(
            INVENTORY_HEAD + "".join(ROWS if rows is None else rows),
            encoding="utf-8",
        )
        data_safety = self.directory / "data-safety.md"
        data_safety.write_text(
            SAFETY_HEAD + "".join(SAFETY_ROWS if safety is None else safety),
            encoding="utf-8",
        )
        manifest = self.directory / "PrivacyInfo.xcprivacy"
        values = {
            "NSPrivacyTracking": False,
            "NSPrivacyTrackingDomains": [],
            "NSPrivacyCollectedDataTypes": TYPES if types is None else types,
        }
        values.update(manifest_extra or {})
        manifest.write_bytes(plistlib.dumps(values))
        return self.run_script(
            "--inventory",
            inventory,
            "--data-safety",
            data_safety,
            "--manifest",
            manifest,
        )

    def run_script(self, *args):
        return subprocess.run(
            [sys.executable, str(SCRIPT), *map(str, args)],
            capture_output=True,
            text=True,
            encoding="utf-8",
        )

    def assert_finding(self, result, text):
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn(text, result.stderr)

    def test_matching_files_pass(self):
        result = self.check()
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_the_repository_files_pass(self):
        result = self.run_script()
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_the_manifest_is_a_runner_resource(self):
        # A file outside the Resources phase never reaches the app bundle.
        project = TOOL.parent / "ios" / "Runner.xcodeproj" / "project.pbxproj"
        text = project.read_text(encoding="utf-8")
        runner = text.split("97C146EC1CF9000F007C117D /* Resources */ = {")[1]
        self.assertIn(
            "PrivacyInfo.xcprivacy in Resources",
            runner.split("};")[0],
        )

    def test_a_type_missing_from_data_safety_fails(self):
        self.assert_finding(
            self.check(safety=SAFETY_ROWS[:1]),
            "Data safety is missing App info and performance / Crash logs",
        )

    def test_a_type_only_in_data_safety_fails(self):
        extra = safety_row("Location / Approximate location", "Name")
        self.assert_finding(
            self.check(safety=[*SAFETY_ROWS, extra]),
            "Data safety declares Location / Approximate location",
        )

    def test_a_type_missing_from_the_manifest_fails(self):
        self.assert_finding(
            self.check(types=TYPES[:1]),
            "privacy manifest is missing CrashData",
        )

    def test_a_type_only_in_the_manifest_fails(self):
        self.assert_finding(
            self.check(types=[*TYPES, collected_type("PreciseLocation")]),
            "privacy manifest declares PreciseLocation",
        )

    def test_a_type_declared_twice_fails(self):
        self.assert_finding(
            self.check(types=[*TYPES, TYPES[0]]),
            "privacy manifest declares Name twice",
        )

    def test_a_collected_row_without_a_reference_fails(self):
        for missing in ("", "not collected"):
            with self.subTest(missing=missing):
                broken = row("Email address", missing, "Name")
                self.assert_finding(
                    self.check(rows=[*ROWS, broken]),
                    "Email address: dataSafetyRef",
                )

    def test_an_on_device_row_must_not_claim_a_type(self):
        broken = row("Cache", "Personal info / Name", "Name", sent="none")
        self.assert_finding(
            self.check(rows=[*ROWS, broken]),
            "Cache: dataSafetyRef",
        )

    def test_a_linked_flag_that_differs_fails(self):
        types = [TYPES[0], collected_type("CrashData", linked=True)]
        self.assert_finding(self.check(types=types), "CrashData: linked")

    def test_a_required_answer_that_differs_fails(self):
        safety = [
            SAFETY_ROWS[0],
            safety_row("App info and performance / Crash logs", "Crash logs"),
        ]
        self.assert_finding(self.check(safety=safety), "Crash logs: required")

    def test_wrong_inventory_rows_in_data_safety_fail(self):
        safety = [safety_row("Personal info / Name", "Theme"), SAFETY_ROWS[1]]
        self.assert_finding(
            self.check(safety=safety),
            "Personal info / Name: inventory rows",
        )

    def test_tracking_fails(self):
        cases = {
            "manifest flag": {"manifest_extra": {"NSPrivacyTracking": True}},
            "domain": {
                "manifest_extra": {"NSPrivacyTrackingDomains": ["ads.example"]}
            },
            "type flag": {
                "types": [collected_type("Name", tracking=True), TYPES[1]]
            },
        }
        for name, arguments in cases.items():
            with self.subTest(name):
                self.assert_finding(self.check(**arguments), "tracking")

    def test_a_type_without_a_purpose_fails(self):
        types = [collected_type("Name", purposes=()), TYPES[1]]
        self.assert_finding(self.check(types=types), "Name: no purpose")

    def test_unreadable_input_fails_closed(self):
        result = self.run_script("--inventory", self.directory / "absent.md")
        self.assertEqual(result.returncode, 2, result.stderr)

    def test_a_file_without_its_table_fails_closed(self):
        empty = self.directory / "empty.md"
        empty.write_text("# Data Inventory\n\n## Data types\n", encoding="utf-8")
        result = self.run_script("--inventory", empty)
        self.assertEqual(result.returncode, 2, result.stderr)


if __name__ == "__main__":
    unittest.main()
