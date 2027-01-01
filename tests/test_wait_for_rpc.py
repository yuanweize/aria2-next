"""Offline regression fixtures for smoke-test readiness and diagnostics."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "wait-for-rpc.sh"


class ReadinessTests(unittest.TestCase):
    def probe(self, responses, running="true"):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            (root / "responses").write_text("\n".join(responses) + "\n")
            for name, body in {
                "docker": """#!/bin/sh
case "$1" in
  inspect)
    case "$3" in
      '{{.State.Running}}') printf '%s\\n' "$RUNNING";;
      *) echo 'status=exited exit=1 error=';;
    esac;;
  logs) echo 'container diagnostic fixture';;
  *) exit 99;;
esac
""",
                "curl": """#!/bin/sh
count=0
[ ! -f "$MOCK_ROOT/calls" ] || count=$(cat "$MOCK_ROOT/calls")
count=$((count + 1))
echo "$count" > "$MOCK_ROOT/calls"
response=$(sed -n "${count}p" "$MOCK_ROOT/responses")
case "$response" in
  reset) echo 'connection reset by peer' >&2; exit 56;;
  refused) echo 'connection refused' >&2; exit 7;;
  malformed) echo '<html>starting</html>';;
  null) echo '{"result":{"version":null}}';;
  empty) echo '{"result":{"version":""}}';;
  ready) echo '{"id":"test","jsonrpc":"2.0","result":{"version":"1.37.0"}}';;
  *) exit 28;;
esac
""",
                "sleep": """#!/bin/sh
echo sleep >> "$MOCK_ROOT/sleeps"
""",
            }.items():
                path = root / name
                path.write_text(body)
                path.chmod(0o700)
            env = dict(os.environ, PATH=f"{root}:{os.environ['PATH']}",
                       MOCK_ROOT=folder, RUNNING=running)
            result = subprocess.run(
                ["sh", str(SCRIPT), "smoke", "http://127.0.0.1:16800/jsonrpc"],
                env=env, text=True, capture_output=True, timeout=15,
            )
            calls = int((root / "calls").read_text()) if (root / "calls").exists() else 0
            sleeps = len((root / "sleeps").read_text().splitlines()) if (root / "sleeps").exists() else 0
            return result, calls, sleeps

    def test_connection_reset_then_ready(self):
        result, calls, sleeps = self.probe(["reset", "ready"])
        self.assertEqual((result.returncode, calls, sleeps), (0, 2, 1))
        self.assertIn("1.37.0", result.stdout)

    def test_invalid_responses_are_not_readiness(self):
        result, calls, sleeps = self.probe(
            ["refused", "malformed", "null", "empty", "ready"]
        )
        self.assertEqual((result.returncode, calls, sleeps), (0, 5, 4))

    def test_terminal_container_state_reports_diagnostics(self):
        result, calls, sleeps = self.probe(["ready"], running="false")
        self.assertEqual((result.returncode, calls, sleeps), (1, 0, 0))
        self.assertIn("status=exited", result.stderr)
        self.assertIn("container diagnostic fixture", result.stderr)

    def test_exhaustion_is_bounded_and_reports_diagnostics(self):
        result, calls, sleeps = self.probe(["reset"] * 15)
        self.assertEqual((result.returncode, calls, sleeps), (1, 15, 14))
        self.assertIn("within 15 attempts", result.stderr)
        self.assertIn("container diagnostic fixture", result.stderr)


if __name__ == "__main__":
    unittest.main()
