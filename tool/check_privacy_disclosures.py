"""Fail when the privacy disclosures disagree (008 SC-008).

The data inventory is the source. Google Play's Data safety answers and the
iOS privacy manifest must declare exactly the data types it names.

Usage:
  check_privacy_disclosures.py [--inventory <data-inventory.md>]
                               [--data-safety <data-safety.md>]
                               [--manifest <PrivacyInfo.xcprivacy>]

Exit codes: 0 pass, 1 findings, 2 bad usage or unreadable input.
"""

import argparse
import plistlib
import sys
from pathlib import Path
from xml.parsers.expat import ExpatError

ROOT = Path(__file__).resolve().parents[1]
INVENTORY = ROOT / "docs" / "release" / "data-inventory.md"
DATA_SAFETY = ROOT / "docs" / "release" / "data-safety.md"
MANIFEST = ROOT / "ios" / "Runner" / "PrivacyInfo.xcprivacy"

INVENTORY_HEADING = "## Data types"
SAFETY_HEADING = "## Data collected and shared"
INVENTORY_COLUMNS = (
    "dataType",
    "purpose",
    "source",
    "storedWhere",
    "sentTo",
    "linkedToGuest",
    "optional",
    "dataSafetyRef",
    "privacyManifestRef",
)
SAFETY_COLUMNS = (
    "dataType",
    "inventory rows",
    "collected",
    "shared",
    "ephemeral",
    "required",
    "purposes",
)
NOT_COLLECTED = "not collected"
KEY = "NSPrivacyCollectedDataType"


class UnreadableInput(Exception):
    pass


def _cells(line):
    return [cell.strip() for cell in line.strip().strip("|").split("|")]


def read_table(path, heading, columns):
    """The rows of the table under [heading], one dict per row."""
    try:
        lines = Path(path).read_text(encoding="utf-8").splitlines()
    except (OSError, UnicodeDecodeError) as error:
        raise UnreadableInput(str(path)) from error
    table = []
    inside = False
    for line in lines:
        if line.startswith("## "):
            inside = line.strip() == heading
        elif inside and line.lstrip().startswith("|"):
            table.append(_cells(line))
    # Header, separator and at least one row.
    if len(table) < 3 or tuple(table[0]) != columns:
        raise UnreadableInput(f"table under '{heading}' in {path}")
    rows = table[2:]
    if any(len(row) != len(columns) for row in rows):
        raise UnreadableInput(f"table under '{heading}' in {path}")
    return [dict(zip(columns, row)) for row in rows]


def _split(cell):
    return [part.strip() for part in cell.split(";") if part.strip()]


def check_inventory(rows):
    findings = []
    for row in rows:
        name = row["dataType"] or "unnamed row"
        for column in INVENTORY_COLUMNS:
            if not row[column]:
                findings.append(f"{name}: {column} is empty")
        for column in ("linkedToGuest", "optional"):
            if row[column] not in ("yes", "no"):
                findings.append(f"{name}: {column} must be yes or no")
        on_device = row["sentTo"] == "none"
        for column in ("dataSafetyRef", "privacyManifestRef"):
            refs = _split(row[column])
            if on_device and refs != [NOT_COLLECTED]:
                findings.append(
                    f"{name}: {column} must be '{NOT_COLLECTED}' "
                    "because nothing leaves the device"
                )
            if not on_device and (not refs or NOT_COLLECTED in refs):
                findings.append(
                    f"{name}: {column} is needed because the value is sent"
                )
    return findings


def _by_reference(rows, column):
    """Declared type -> the inventory rows that name it."""
    types = {}
    for row in rows:
        if row["sentTo"] == "none":
            continue
        for ref in _split(row[column]):
            if ref != NOT_COLLECTED:
                types.setdefault(ref, []).append(row)
    return types


def check_data_safety(inventory, rows):
    expected = _by_reference(inventory, "dataSafetyRef")
    findings = []
    seen = set()
    for row in rows:
        data_type = row["dataType"]
        if data_type in seen:
            findings.append(f"Data safety declares {data_type} twice")
            continue
        seen.add(data_type)
        sources = expected.get(data_type)
        if sources is None:
            findings.append(
                f"Data safety declares {data_type}, "
                "which no inventory row sends"
            )
            continue
        if row["collected"] != "Yes":
            findings.append(f"{data_type}: collected must be Yes")
        names = sorted(source["dataType"] for source in sources)
        if sorted(_split(row["inventory rows"])) != names:
            findings.append(
                f"{data_type}: inventory rows must be {'; '.join(names)}"
            )
        required = (
            "Required"
            if any(source["optional"] == "no" for source in sources)
            else "Optional"
        )
        if row["required"] != required:
            findings.append(f"{data_type}: required must be {required}")
    findings.extend(
        f"Data safety is missing {data_type}"
        for data_type in sorted(set(expected) - seen)
    )
    return findings


def read_manifest(path):
    try:
        with open(path, "rb") as stream:
            values = plistlib.load(stream)
    except (OSError, ValueError, ExpatError) as error:
        raise UnreadableInput(str(path)) from error
    if not isinstance(values, dict) or not isinstance(
        values.get("NSPrivacyCollectedDataTypes"), list
    ):
        raise UnreadableInput(str(path))
    if any(
        not isinstance(entry, dict)
        for entry in values["NSPrivacyCollectedDataTypes"]
    ):
        raise UnreadableInput(str(path))
    return values


def check_manifest(inventory, values):
    expected = _by_reference(inventory, "privacyManifestRef")
    findings = []
    if values.get("NSPrivacyTracking") is not False:
        findings.append("privacy manifest: tracking must be false")
    if values.get("NSPrivacyTrackingDomains"):
        findings.append("privacy manifest: no tracking domain is allowed")
    seen = set()
    for entry in values["NSPrivacyCollectedDataTypes"]:
        name = str(entry.get(KEY, "")).removeprefix(KEY)
        if name in seen:
            findings.append(f"privacy manifest declares {name} twice")
            continue
        seen.add(name)
        if entry.get(f"{KEY}Tracking") is not False:
            findings.append(f"{name}: tracking must be false")
        if not entry.get(f"{KEY}Purposes"):
            findings.append(f"{name}: no purpose")
        sources = expected.get(name)
        if sources is None:
            findings.append(
                f"privacy manifest declares {name}, "
                "which no inventory row sends"
            )
            continue
        linked = any(source["linkedToGuest"] == "yes" for source in sources)
        if entry.get(f"{KEY}Linked") is not linked:
            findings.append(
                f"{name}: linked must be {str(linked).lower()} "
                "as the inventory says"
            )
    findings.extend(
        f"privacy manifest is missing {name}"
        for name in sorted(set(expected) - seen)
    )
    return findings


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--inventory", default=INVENTORY)
    parser.add_argument("--data-safety", default=DATA_SAFETY)
    parser.add_argument("--manifest", default=MANIFEST)
    args = parser.parse_args(argv)
    try:
        inventory = read_table(
            args.inventory, INVENTORY_HEADING, INVENTORY_COLUMNS
        )
        safety = read_table(args.data_safety, SAFETY_HEADING, SAFETY_COLUMNS)
        manifest = read_manifest(args.manifest)
    except UnreadableInput as error:
        print(
            f"Unable to read {error}; the check failed closed.",
            file=sys.stderr,
        )
        return 2
    findings = [
        *check_inventory(inventory),
        *check_data_safety(inventory, safety),
        *check_manifest(inventory, manifest),
    ]
    for finding in findings:
        print(finding, file=sys.stderr)
    print(
        "Privacy disclosure check failed."
        if findings
        else "Privacy disclosures match."
    )
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main())
