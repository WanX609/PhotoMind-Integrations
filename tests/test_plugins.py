import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

from tools.package import CLIENTS, ROOT, files


class Packaging(unittest.TestCase):
    def test_manifests(self):
        for platform, agent in CLIENTS.items():
            with self.subTest(platform=platform):
                base, paths = files(platform)
                meta = json.loads((base / paths[0]).read_text(encoding="utf8"))
                self.assertRegex(meta["version"], r"^\d+\.\d+\.\d+$")
                self.assertEqual(meta["license"], "MIT")
                skill = (base / "skills/photomind/SKILL.md").read_text(encoding="utf8")
                self.assertIn(f'--agent "{agent}"', skill)
                self.assertIn("--base REV", skill)
                self.assertLess(len(skill), 2500)
                if platform == "codex":
                    self.assertIs(meta["requires_local_executor"], True)
                    listing = meta["interface"]
                    self.assertTrue(0 < len(listing["shortDescription"]) <= 30)
                    for key in ("composerIcon", "logo"):
                        self.assertIn(listing[key].removeprefix("./"), paths)
                if platform == "dsh":
                    patch = (base / meta["dsh"]["bundle"]["patch"]).read_text()
                    self.assertIn("name: " + meta["name"], patch)
                else:
                    folder = ".agents/plugins" if platform == "codex" else ".claude-plugin"
                    market = json.loads((ROOT / folder / "marketplace.json").read_text())
                    plugin, = market["plugins"]
                    self.assertEqual(plugin["name"], meta["name"])
                    source = plugin["source"]
                    self.assertEqual(ROOT / (source["path"] if isinstance(source, dict) else source), base)


@unittest.skipIf(os.name == "nt", "Windows uses discover.ps1")
class Discovery(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.bin = self.root / "画 室" / "impasto"
        self.bin.parent.mkdir()
        self.stub("Impasto 0.9.0")

    def stub(self, version):
        self.bin.write_text(f'#!/bin/sh\n[ "$1" = --version ] || exit 9\necho "{version}"\n')
        self.bin.chmod(0o700)

    def discover(self, code, **env):
        result = subprocess.run(["/bin/sh", ROOT / "shared/discover.sh"], cwd=self.root,
                                env={"HOME": str(self.root), "PATH": str(self.bin.parent), **env},
                                text=True, capture_output=True)
        self.assertEqual(result.returncode, code, result.stderr)
        self.assertEqual(result.stdout.strip(), str(self.bin) if code == 0 else "")

    def test_path_and_override(self):
        self.discover(0)
        self.discover(0, PATH="", PHOTOMIND_CLI=str(self.bin))
        self.discover(1, PHOTOMIND_CLI="/missing/tool")
        self.discover(1, PHOTOMIND_CLI="./impasto")

    def test_incompatible_or_denied(self):
        self.stub("Impasto 0.8.9")
        self.discover(2)
        self.stub("Other 0.9.0")
        self.discover(2)
        self.bin.chmod(0o600)
        self.discover(1, PHOTOMIND_CLI=str(self.bin))

    def test_skip_current_directory(self):
        (self.root / "impasto").symlink_to(self.bin)
        self.discover(1, PATH=f".::{self.root}")
