"""Mock only HTTPS transport. Optionally use actual packaged plugins and native engine."""
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile
import unittest
from unittest.mock import patch

from tools.package import ROOT


@unittest.skipUnless(os.uname().sysname == "Linux" if hasattr(os, "uname") else False, "Linux")
class Install(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="画 室 ")
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.base = self.home / ".photomind/headless"
        self.skill = ROOT / "shared"
        self.archive = self.home / "photomind-linux-x86_64.tar.gz"
        curl = self.home / "curl"
        curl.write_text("""#!/bin/sh
set -eu
while [ "$1" != -o ]; do shift; done
echo "$3" >> "$HOME/requests"
case "$3" in
    https://github.com/WanX609/PhotoMind/releases/download/"$PM_EXPECTED_TAG"/photomind-linux-x86_64.tar.gz*)
        cp "$HOME/${3##*/}" "$2" ;;
    *) exit 9 ;;
esac
""")
        curl.chmod(0o700)
        tag = (self.skill / "headless.version").read_text().strip()
        self.assertRegex(tag, r"^(headless-0\.9\.\d+-\d+|v\d+\.\d+\.\d+)$")
        self.env = {"HOME": str(self.home), "PATH": f"{self.home}:/usr/bin:/bin", "PM_EXPECTED_TAG": tag}

    def fixture(self, version):
        exe = self.home / "fake"
        exe.write_text(f'#!/bin/sh\necho "Impasto {version}"\n')
        exe.chmod(0o700)
        with tarfile.open(self.archive, "w:gz") as output:
            output.add(exe, "impasto")
        sha = hashlib.sha256(self.archive.read_bytes()).hexdigest()
        Path(str(self.archive) + ".sha256").write_text(f"{sha}  {self.archive.name}\n")

    def invoke(self, *args, success=True):
        result = subprocess.run(["sh", self.skill / "install.sh", *args], cwd=self.home,
                                env=self.env, capture_output=True, text=True, timeout=90)
        self.assertEqual(result.returncode == 0, success, result.stderr)
        return result.stdout.strip()

    def test_consent_reuse_failure_and_recovery(self):
        self.invoke(success=False)
        self.env["PHOTOMIND_CLI"] = "/missing"
        self.invoke("--install", success=False)
        del self.env["PHOTOMIND_CLI"]
        self.assertFalse((self.home / "requests").exists())
        self.fixture("0.9.0")
        first = self.invoke("--install")
        self.assertEqual(first, self.invoke("--install"))
        self.assertEqual(len((self.home / "requests").read_text().splitlines()), 2)
        self.archive.write_bytes(b"corrupt")
        self.invoke("--update", success=False)
        self.fixture("0.8.1")
        self.invoke("--update", success=False)
        self.assertEqual(first, self.invoke("--install"))
        self.assertEqual(len(list(self.base.glob("engine.*"))), 1)
        self.fixture("0.9.1")
        self.assertNotEqual(first, self.invoke("--update"))
        self.assertTrue(Path(first).exists())

    @unittest.skipUnless(os.getenv("PM_BUNDLE"), "set PM_BUNDLE to a native tar.gz")
    def test_packaged_first_paint(self):
        from engine import Engine
        for suffix in ("", ".sha256"):
            shutil.copy(os.environ["PM_BUNDLE"] + suffix, str(self.archive) + suffix)
        for client in ("codex", "claude", "dsh"):
            with self.subTest(client=client):
                if self.base.exists():
                    shutil.rmtree(self.base)
                ext = "tgz" if client == "dsh" else "zip"
                package, = (ROOT / "dist").glob(f"*{client}*.{ext}")
                dest = self.home / client
                shutil.unpack_archive(package, dest, **({"filter": "data"} if ext == "tgz" else {}))
                self.skill, = dest.rglob("skills/photomind")
                first = self.invoke("--install")
                self.assertEqual(first, self.invoke("--install"))
                with patch.dict(os.environ, self.env, clear=True):
                    Engine().run_session(dest, self.skill)
        self.assertEqual(len((self.home / "requests").read_text().splitlines()), 6)
