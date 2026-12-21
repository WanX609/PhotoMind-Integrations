"""Opt-in public CLI smoke test. All artwork lives in a temporary directory."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

from PIL import Image


class Engine(unittest.TestCase):
    def test_roundtrip(self):
        with tempfile.TemporaryDirectory() as folder:
            self.run_session(Path(folder))

    def run_session(self, root, skill=None):
        env = dict(os.environ, IMPASTO_LIVE="0", PYTHONUTF8="1")
        shared = skill or Path(__file__).resolve().parents[1] / "shared"
        if os.name == "nt":
            env["PM_DISCOVER"] = str(shared / "discover.ps1")
            command = [
                "powershell.exe", "-NoProfile", "-NonInteractive", "-Command",
                "[Console]::OutputEncoding = [Text.Encoding]::UTF8; "
                "$ErrorActionPreference='Stop'; & $env:PM_DISCOVER | ConvertTo-Json -Compress",
            ]
            info = json.loads(subprocess.check_output(command, cwd=root, env=env, encoding="utf8"))
            cli = [info["cli"], *info["prefix"]]
        else:
            cli = [subprocess.check_output(
                ["sh", shared / "discover.sh"], cwd=root, env=env, text=True
            ).strip()]

        def call(*args, status=0):
            proc = subprocess.run([*cli, *args], cwd=root, env=env, capture_output=True,
                                  encoding="utf8", timeout=60)
            self.assertEqual(proc.returncode, status, proc.stderr or proc.stdout)
            return json.loads(proc.stderr if status else proc.stdout)

        file = "新 画.photomind"
        original = call("new", file, "160", "120")["revision"]
        marks = [{"op": "layer", "name": "光"},
                 {"op": "stroke", "path": [[20, 30], [80, 50]], "size": 8, "color": "#237eb1"}]
        (root / "marks.json").write_text(json.dumps(marks, ensure_ascii=False), encoding="utf8")
        request = ["--base", original, "--input", "marks.json"]
        call("preview-edit", file, "trial.png", *request)
        self.assertEqual(call("info", file)["revision"], original)
        first = call("apply", file, *request, "--changes", "changes.png")["revision"]
        self.assertNotEqual(original, first)
        self.assertEqual(call("apply", file, *request, status=3)["error"], "ConflictError")
        self.assertEqual(call("info", file, "--tags")["revision"], first)
        second = call("apply", file, "--base", first, "--json",
                      json.dumps([dict(marks[1], path=[[10, 80], [90, 90]])]))["revision"]
        self.assertNotEqual(first, second)
        call("preview", file, "view.png", "--size", "160")
        for name in ("trial", "changes", "view"):
            with Image.open(root / f"{name}.png") as image:
                image.verify()
        self.assertTrue(call("preflight", file, "psd")["ready"])
        for fmt in ("png", "psd"):
            result = call("export", file, "--format", fmt, "--revision", second)
            path = root / result["output"]
            if fmt == "png":
                with Image.open(path) as image:
                    self.assertEqual(image.size, (160, 120))
                    self.assertGreater(image.getpixel((50, 40))[3], 0)
            else:
                self.assertEqual(path.read_bytes()[:4], b"8BPS")
                self.assertFalse(result["flattened"])
        if os.getenv("TEST_VIDEO") == "1":
            result = call("export", file, "--format", "mp4", "--duration", "1", "--resolution", "0")
            self.assertEqual((root / result["output"]).read_bytes()[4:8], b"ftyp")


if __name__ == "__main__":
    unittest.main()
