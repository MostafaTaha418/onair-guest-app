"""Validate the Production configuration before building a store release."""

import json
import re
import sys
from pathlib import Path
from urllib.parse import urlsplit

from secret_checks import jwt_payload, secret_labels

REQUIRED_KEYS = {
    "FLAVOR", "SUPABASE_URL", "SUPABASE_ANON_KEY", "NODE_API_BASE_URL", "LINK_DOMAIN"
}
# Optional: the public Google OAuth client IDs. BACKEND_MODE may only say
# "remote": the in-memory mock never ships (specs/008 FR-033a).
OPTIONAL_KEYS = {"BACKEND_MODE", "GOOGLE_SERVER_CLIENT_ID", "GOOGLE_IOS_CLIENT_ID"}
LINK_DOMAIN = "on-air.website"


def validate(values):
    if (not isinstance(values, dict) or not REQUIRED_KEYS <= set(values)
            or not set(values) <= REQUIRED_KEYS | OPTIONAL_KEYS):
        raise ValueError("Environment has a missing or an unknown key.")
    if any(not isinstance(v, str) or not v.strip() or v != v.strip() for v in values.values()):
        raise ValueError("Environment values must be nonempty trimmed strings.")
    if values["FLAVOR"] != "production":
        raise ValueError("FLAVOR must be production.")
    if values.get("BACKEND_MODE", "remote") != "remote":
        raise ValueError("BACKEND_MODE must be absent or remote.")
    for name in ("SUPABASE_URL", "NODE_API_BASE_URL"):
        url = urlsplit(values[name])
        if (url.scheme != "https" or not url.hostname or url.username or url.password
                or url.query or url.fragment or any(c.isspace() for c in values[name])):
            raise ValueError(f"{name} must be an HTTPS endpoint without credentials, query or fragment.")
    if values["LINK_DOMAIN"] != LINK_DOMAIN:
        raise ValueError(f"LINK_DOMAIN must be {LINK_DOMAIN}.")
    for value in values.values():
        if secret_labels(value.encode()):
            raise ValueError("A forbidden server credential was supplied in client configuration.")
    # The app refuses to start with such a value (EnvConfig).
    for name in ("GOOGLE_SERVER_CLIENT_ID", "GOOGLE_IOS_CLIENT_ID"):
        if "secret" in values.get(name, "").lower():
            raise ValueError(f"{name} must be a public client ID.")
    key = values["SUPABASE_ANON_KEY"]
    claims = jwt_payload(key)
    if not re.fullmatch(r"sb_publishable_[A-Za-z0-9_-]{12,}", key) and not (
        claims and claims.get("role") == "anon"
    ):
        raise ValueError("SUPABASE_ANON_KEY must be a publishable key or legacy anon JWT.")


def main():
    try:
        if len(sys.argv) != 2:
            raise ValueError("Usage: validate_production_env.py <environment-json>")
        validate(json.loads(Path(sys.argv[1]).read_text(encoding="utf-8-sig")))
    except (OSError, ValueError):
        # The reason is not echoed: it could quote a value.
        print("Production configuration rejected: check the documented keys, URLs and public key.", file=sys.stderr)
        return 1
    print("Production environment validation passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
