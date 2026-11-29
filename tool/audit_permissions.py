"""Fail on a permission or asset a store build must not carry (008 FR-032).

Usage:
  audit_permissions.py [--android <merged AndroidManifest.xml>]
                       [--ios <Info.plist>] [--assets <app.aab>]

Exit codes: 0 pass, 1 findings, 2 bad usage or unreadable input.
"""

import argparse
import plistlib
import sys
import xml.etree.ElementTree as ElementTree
import zipfile
from xml.parsers.expat import ExpatError

ANDROID_NAME = "{http://schemas.android.com/apk/res/android}name"

# A new permission needs a reason here and a line in the data inventory.
# The advertising ID and every location permission stay off this list.
ALLOWED_PERMISSIONS = frozenset(
    {
        "android.permission.INTERNET",
        "android.permission.ACCESS_NETWORK_STATE",
        "android.permission.POST_NOTIFICATIONS",
        # Support and damage-claim attachments.
        "android.permission.CAMERA",
        "android.permission.READ_MEDIA_IMAGES",
        # Firebase Cloud Messaging.
        "android.permission.WAKE_LOCK",
        "android.permission.RECEIVE_BOOT_COMPLETED",
        "com.google.android.c2dm.permission.RECEIVE",
    }
)
# androidx.core declares and uses this one inside the app itself.
ALLOWED_SUFFIXES = (".DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION",)
APPLICATION_IDS = ("com.onair.guest", "com.onair.guest.staging")


class UnreadableInput(Exception):
    pass


def _allowed(name):
    if name in ALLOWED_PERMISSIONS:
        return True
    return any(
        name == application + suffix
        for application in APPLICATION_IDS
        for suffix in ALLOWED_SUFFIXES
    )


def audit_android(path):
    try:
        root = ElementTree.parse(path).getroot()
    except (OSError, ElementTree.ParseError) as error:
        raise UnreadableInput("Android manifest") from error
    if root.tag != "manifest":
        raise UnreadableInput("Android manifest")
    findings = []
    for element in root:
        if not element.tag.startswith("uses-permission"):
            continue
        name = element.get(ANDROID_NAME, "")
        if "LOCATION" in name:
            findings.append(f"location permission {name}")
        elif not _allowed(name):
            findings.append(f"permission outside the allow-list: {name}")
    return findings


def audit_ios(path):
    try:
        with open(path, "rb") as stream:
            values = plistlib.load(stream)
    except (OSError, ValueError, ExpatError) as error:
        raise UnreadableInput("Info.plist") from error
    if not isinstance(values, dict):
        raise UnreadableInput("Info.plist")
    return [
        f"location usage key {key}"
        for key in sorted(values)
        if key.startswith("NSLocation")
    ]


def audit_assets(path):
    try:
        with zipfile.ZipFile(path) as archive:
            names = archive.namelist()
    except (OSError, zipfile.BadZipFile) as error:
        raise UnreadableInput("build archive") from error
    assets = [name for name in names if "flutter_assets/" in name]
    if not assets:
        raise UnreadableInput("build archive without Flutter assets")
    return [
        f"mock fixture bundled: {name}"
        for name in assets
        if "/fixtures/" in name
    ]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--android", metavar="MANIFEST")
    parser.add_argument("--ios", metavar="PLIST")
    parser.add_argument("--assets", metavar="AAB")
    args = parser.parse_args(argv)
    audits = [
        (audit, path)
        for audit, path in (
            (audit_android, args.android),
            (audit_ios, args.ios),
            (audit_assets, args.assets),
        )
        if path
    ]
    if not audits:
        parser.error("give at least one of --android, --ios or --assets")
    try:
        findings = [finding for audit, path in audits for finding in audit(path)]
    except UnreadableInput as error:
        print(f"Unable to read the {error}; audit failed closed.", file=sys.stderr)
        return 2
    for finding in findings:
        print(finding, file=sys.stderr)
    print("Store build audit failed." if findings else "Store build audit passed.")
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main())
