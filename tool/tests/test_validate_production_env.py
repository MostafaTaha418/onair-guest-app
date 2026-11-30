import base64
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

from validate_production_env import validate


def token(role):
    def encoded(value):
        return base64.urlsafe_b64encode(value.encode()).decode().rstrip("=")
    return ".".join((
        encoded('{"alg":"HS256"}'),
        encoded(json.dumps({"role": role})),
        encoded("test-signature"),
    ))


def valid_env():
    return {
        "FLAVOR": "production",
        "SUPABASE_URL": "https://test-project.supabase.co",
        "SUPABASE_ANON_KEY": "sb_" + "publishable_" + "p" * 32,
        "NODE_API_BASE_URL": "https://api.example.com",
        "LINK_DOMAIN": "on-air.website",
    }


class ProductionEnvironmentTest(unittest.TestCase):
    def assert_rejected(self, values):
        with self.assertRaises(ValueError):
            validate(values)

    def test_accepts_publishable_and_legacy_anon_keys(self):
        validate(valid_env())
        validate({**valid_env(), "SUPABASE_ANON_KEY": token("anon")})

    def test_accepts_remote_mode_and_public_google_ids(self):
        validate({
            **valid_env(),
            "BACKEND_MODE": "remote",
            "GOOGLE_SERVER_CLIENT_ID": "1-a.apps.googleusercontent.com",
            "GOOGLE_IOS_CLIENT_ID": "1-b.apps.googleusercontent.com",
        })

    def test_rejects_missing_and_unknown_keys(self):
        for name in valid_env():
            with self.subTest(missing=name):
                values = valid_env()
                del values[name]
                self.assert_rejected(values)
        self.assert_rejected({**valid_env(), "KASHIER_KEY": "x"})
        self.assert_rejected([])

    def test_rejects_empty_or_untrimmed_values(self):
        for value in ("", " ", " https://api.example.com", 7):
            with self.subTest(value=value):
                self.assert_rejected(
                    {**valid_env(), "NODE_API_BASE_URL": value}
                )
        self.assert_rejected({**valid_env(), "GOOGLE_IOS_CLIENT_ID": ""})

    def test_rejects_wrong_flavor_mode_and_domain(self):
        cases = [
            ("FLAVOR", "staging"),
            ("BACKEND_MODE", "mock"),
            ("LINK_DOMAIN", "example.com"),
            ("LINK_DOMAIN", "on-air.website.evil.com"),
            ("LINK_DOMAIN", "https://on-air.website"),
        ]
        for key, value in cases:
            with self.subTest(key=key, value=value):
                self.assert_rejected({**valid_env(), key: value})

    def test_rejects_unsafe_endpoints(self):
        for key in ("SUPABASE_URL", "NODE_API_BASE_URL"):
            for value in (
                "http://api.example.com",
                "https://user:pass@api.example.com",
                "https://api.example.com?key=1",
                "https://api.example.com#x",
                "https:///path",
                "https://api.exam ple.com",
            ):
                with self.subTest(key=key, value=value):
                    self.assert_rejected({**valid_env(), key: value})

    def test_rejects_privileged_or_unknown_client_keys(self):
        for value in (
            token("service" + "_role"),
            "sb_" + "secret_" + "a" * 32,
            "invalid",
        ):
            with self.subTest(value=value[:10]):
                self.assert_rejected(
                    {**valid_env(), "SUPABASE_ANON_KEY": value}
                )

    def test_rejects_a_secret_in_any_value(self):
        self.assert_rejected({
            **valid_env(),
            "GOOGLE_SERVER_CLIENT_ID": "sb_" + "secret_" + "a" * 32,
        })
        self.assert_rejected({
            **valid_env(),
            "GOOGLE_SERVER_CLIENT_ID": "client-secret-value",
        })

    def test_cli_reports_without_echoing_values(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "env.json"
            tool = str(TOOL / "validate_production_env.py")
            secret = "sb_" + "secret_" + "a" * 32
            for content, code in (
                ('{"broken": "' + secret, 1),
                (json.dumps({**valid_env(), "SUPABASE_ANON_KEY": secret}), 1),
                (json.dumps(valid_env()), 0),
            ):
                path.write_text(content, encoding="utf-8")
                result = subprocess.run(
                    [sys.executable, tool, str(path)],
                    capture_output=True,
                    text=True,
                )
                self.assertEqual(result.returncode, code)
                self.assertNotIn(secret, result.stdout + result.stderr)


if __name__ == "__main__":
    unittest.main()
