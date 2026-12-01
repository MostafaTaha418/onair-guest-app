"""The Xcode step that uploads dSYMs to Crashlytics (specs/008 T003).

It runs only in a Release build on a Mac, so its search for the upload script is
checked here: `flutter build` clones Swift packages under the Flutter build
folder, and a build started in Xcode keeps them in DerivedData.
"""

import os
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PROJECT = (ROOT / "ios" / "Runner.xcodeproj" / "project.pbxproj").read_text(
    encoding="utf-8"
)
CHECKOUT = Path("SourcePackages/checkouts/firebase-ios-sdk/Crashlytics")
SHELL = shutil.which("sh")


def script():
    phase = re.search(
        r"/\* Upload Crashlytics Symbols \*/ = \{.*?shellScript = \"(.*?)\";\n",
        PROJECT,
        re.S,
    )
    assert phase, "the upload phase is missing"
    return re.sub(
        r"\\(.)",
        lambda match: "\n" if match.group(1) == "n" else match.group(1),
        phase.group(1),
    )


@unittest.skipUnless(SHELL, "needs a POSIX shell")
class CrashlyticsPhaseTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.app = self.root / "app"
        self.derived = self.root / "DerivedData" / "Runner-abc"

    def install(self, packages_parent, name):
        run = packages_parent / CHECKOUT / "run"
        run.parent.mkdir(parents=True)
        run.write_text(f"#!/bin/sh\necho ran-{name}\n", newline="\n")
        run.chmod(0o755)

    def run_phase(self, debug_format="dwarf-with-dsym"):
        # BUILD_ROOT as in an archive: Flutter leaves it in DerivedData.
        environment = dict(
            os.environ,
            DEBUG_INFORMATION_FORMAT=debug_format,
            FLUTTER_APPLICATION_PATH=self.app.as_posix(),
            FLUTTER_BUILD_DIR="build",
            BUILD_ROOT=(self.derived / "Build" / "Products").as_posix(),
        )
        return subprocess.run(
            [SHELL, "-c", script()],
            env=environment,
            capture_output=True,
            text=True,
        )

    def test_finds_the_packages_of_a_flutter_build(self):
        self.install(self.app / "build" / "ios", "flutter")
        result = self.run_phase()
        self.assertEqual(result.stdout.strip(), "ran-flutter", result.stderr)
        self.assertEqual(result.returncode, 0)

    def test_finds_the_packages_of_an_xcode_build(self):
        self.install(self.derived, "xcode")
        result = self.run_phase()
        self.assertEqual(result.stdout.strip(), "ran-xcode", result.stderr)
        self.assertEqual(result.returncode, 0)

    def test_a_release_build_without_the_script_fails(self):
        result = self.run_phase()
        self.assertEqual(result.returncode, 1)
        self.assertIn("Crashlytics upload script not found", result.stderr)

    def test_a_debug_build_uploads_nothing(self):
        result = self.run_phase(debug_format="dwarf")
        self.assertEqual((result.returncode, result.stdout), (0, ""))


if __name__ == "__main__":
    unittest.main()
