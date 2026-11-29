"""Store artifacts: the secret scan and the permission audit (008 T016)."""

import plistlib
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]

SECRET = "sb_" + "secret_" + "a" * 32
PUBLIC = "sb_" + "publishable_" + "p" * 32
ANDROID_NS = "http://schemas.android.com/apk/res/android"


def run(script, *args):
    return subprocess.run(
        [sys.executable, str(TOOL / script), *map(str, args)],
        capture_output=True,
        text=True,
    )


def manifest(*permissions, extra=""):
    uses = "".join(
        f'<uses-permission android:name="{name}"/>' for name in permissions
    )
    return (
        f'<manifest xmlns:android="{ANDROID_NS}" package="com.onair.guest">'
        f"{uses}{extra}<application/></manifest>"
    )


ALLOWED = (
    "android.permission.INTERNET",
    "android.permission.ACCESS_NETWORK_STATE",
    "android.permission.POST_NOTIFICATIONS",
    "android.permission.CAMERA",
    "android.permission.READ_MEDIA_IMAGES",
    "android.permission.WAKE_LOCK",
    "android.permission.RECEIVE_BOOT_COMPLETED",
    "com.google.android.c2dm.permission.RECEIVE",
    "com.onair.guest.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION",
)


class ArtifactTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.directory = Path(directory.name)

    def archive(self, name, entries):
        path = self.directory / name
        with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as archive:
            for entry, data in entries.items():
                archive.writestr(entry, data)
        return path

    def file(self, name, data):
        path = self.directory / name
        path.write_bytes(data if isinstance(data, bytes) else data.encode())
        return path


class StoreSecretScanTest(ArtifactTest):
    def assert_scan_fails(self, path, entry):
        result = run("scan_build_for_secrets.py", path)
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn(entry, result.stderr)
        self.assertNotIn(SECRET, result.stdout + result.stderr)

    def test_a_secret_in_an_app_bundle_fails(self):
        path = self.archive(
            "app.aab",
            {"base/dex/classes.dex": b"\0dex\0" + SECRET.encode()},
        )
        self.assert_scan_fails(path, "base/dex/classes.dex")

    def test_a_secret_in_an_ipa_binary_or_plist_fails(self):
        for entry, data in (
            ("Payload/Runner.app/Runner", b"\xcf\xfa\xed\xfe" + SECRET.encode()),
            (
                "Payload/Runner.app/Info.plist",
                plistlib.dumps({"Key": SECRET}, fmt=plistlib.FMT_BINARY),
            ),
        ):
            with self.subTest(entry=entry):
                self.assert_scan_fails(self.archive("app.ipa", {entry: data}), entry)

    def test_clean_store_archives_pass(self):
        for name, entry in (
            ("app.aab", "base/dex/classes.dex"),
            ("app.ipa", "Payload/Runner.app/Runner"),
        ):
            with self.subTest(name=name):
                result = run(
                    "scan_build_for_secrets.py",
                    self.archive(name, {entry: PUBLIC}),
                )
                self.assertEqual(result.returncode, 0, result.stderr)


class AndroidAuditTest(ArtifactTest):
    def audit(self, xml):
        return run(
            "audit_permissions.py",
            "--android",
            self.file("AndroidManifest.xml", xml),
        )

    def test_the_allow_list_passes(self):
        result = self.audit(manifest(*ALLOWED))
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_a_location_permission_fails(self):
        for name in (
            "android.permission.ACCESS_FINE_LOCATION",
            "android.permission.ACCESS_COARSE_LOCATION",
            "android.permission.ACCESS_BACKGROUND_LOCATION",
            "android.permission.ACCESS_MEDIA_LOCATION",
        ):
            with self.subTest(name=name):
                result = self.audit(manifest(*ALLOWED, name))
                self.assertEqual(result.returncode, 1)
                self.assertIn(name, result.stderr)

    def test_the_advertising_id_and_unknown_permissions_fail(self):
        for name in (
            "com.google.android.gms.permission.AD_ID",
            "android.permission.READ_CONTACTS",
            "com.google.android.gms.permission.ACTIVITY_RECOGNITION",
        ):
            with self.subTest(name=name):
                result = self.audit(manifest(*ALLOWED, name))
                self.assertEqual(result.returncode, 1)
                self.assertIn(name, result.stderr)

    def test_the_sdk_23_permission_element_is_checked_too(self):
        extra = (
            "<uses-permission-sdk-23 "
            'android:name="android.permission.ACCESS_FINE_LOCATION"/>'
        )
        self.assertEqual(self.audit(manifest(*ALLOWED, extra=extra)).returncode, 1)

    def test_an_unreadable_or_empty_manifest_fails_closed(self):
        self.assertEqual(self.audit("not xml").returncode, 2)
        self.assertEqual(self.audit("<resources/>").returncode, 2)


class IosAuditTest(ArtifactTest):
    def audit(self, values, fmt=plistlib.FMT_XML):
        return run(
            "audit_permissions.py",
            "--ios",
            self.file("Info.plist", plistlib.dumps(values, fmt=fmt)),
        )

    def test_camera_and_photos_pass(self):
        result = self.audit(
            {"NSCameraUsageDescription": "x", "NSPhotoLibraryUsageDescription": "x"}
        )
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_any_location_key_fails_in_both_formats(self):
        for fmt in (plistlib.FMT_XML, plistlib.FMT_BINARY):
            for key in (
                "NSLocationWhenInUseUsageDescription",
                "NSLocationAlwaysAndWhenInUseUsageDescription",
            ):
                with self.subTest(key=key, fmt=fmt):
                    result = self.audit({key: "x"}, fmt)
                    self.assertEqual(result.returncode, 1)
                    self.assertIn(key, result.stderr)

    def test_an_unreadable_plist_fails_closed(self):
        result = run("audit_permissions.py", "--ios", self.file("Info.plist", "junk"))
        self.assertEqual(result.returncode, 2)


class AssetAuditTest(ArtifactTest):
    def audit(self, entries):
        return run(
            "audit_permissions.py",
            "--assets",
            self.archive("app.aab", entries),
        )

    def test_a_bundled_mock_fixture_fails(self):
        entry = (
            "base/assets/flutter_assets/lib/features/listings/data/"
            "fixtures/home.json"
        )
        result = self.audit({entry: "{}"})
        self.assertEqual(result.returncode, 1)
        self.assertIn(entry, result.stderr)

    def test_a_bundle_without_fixtures_passes(self):
        result = self.audit(
            {"base/assets/flutter_assets/assets/images/social/google.png": "x"}
        )
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_a_bundle_without_flutter_assets_fails_closed(self):
        self.assertEqual(self.audit({"base/dex/classes.dex": "x"}).returncode, 2)


class UsageTest(unittest.TestCase):
    def test_the_audit_needs_at_least_one_input(self):
        self.assertEqual(run("audit_permissions.py").returncode, 2)


if __name__ == "__main__":
    unittest.main()
