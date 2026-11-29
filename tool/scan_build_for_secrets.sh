#!/usr/bin/env bash
# Usage: scan_build_for_secrets.sh <app.apk | app.aab | app.ipa>
# Exits 1 on a forbidden secret and 2 when the archive cannot be read.
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
exec python3 "$script_dir/scan_build_for_secrets.py" "$@"
