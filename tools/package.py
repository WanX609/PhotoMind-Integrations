"""Sync self-contained plugin trees or package one/all without publishing."""
import argparse
import hashlib
import json
import os
import subprocess
import tarfile
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]
CLIENTS = {"codex": "Codex", "claude": "Claude Code", "dsh": "DSH"}
DIST = ROOT / "dist"


def files(platform, sync=False):
    base = ROOT / "plugins" / platform
    manifest = "package.json" if platform == "dsh" else f".{platform}-plugin/plugin.json"
    paths = [manifest]
    if platform == "dsh":
        paths.extend(["index.js", "cordis.patch.yml"])
    for name in ("LICENSE", "SKILL.md", "help.md", "discover.sh", "discover.ps1",
                 "install.sh", "install.ps1", "headless.version"):
        if name == "LICENSE":
            source, path = ROOT / name, name
        else:
            source, path = ROOT / "shared" / name, f"skills/photomind/{name}"
        data = source.read_text(encoding="utf8").replace("@CLIENT@", CLIENTS[platform]).encode()
        target = base / path
        if sync:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(data)
        if target.read_bytes() != data:
            raise SystemExit(f"Stale {target}. Run python tools/package.py --sync")
        paths.append(path)
    if platform != "dsh":
        icon = ".claude-plugin/icon.png" if platform == "claude" else "assets/icon.png"
        data = (ROOT / "shared/icon.png").read_bytes()
        if sync:
            (base / icon).parent.mkdir(exist_ok=True)
            (base / icon).write_bytes(data)
        if (base / icon).read_bytes() != data:
            raise SystemExit(f"Stale {icon}. Run python tools/package.py --sync")
        paths.append(icon)
    return base, paths


def build(platform):
    base, paths = files(platform)
    version = json.loads((base / paths[0]).read_text(encoding="utf8"))["version"]
    DIST.mkdir(exist_ok=True)
    if platform == "dsh":
        subprocess.run(["npm.cmd" if os.name == "nt" else "npm", "pack",
                        "--ignore-scripts", "--pack-destination", str(DIST)], cwd=base, check=True)
        archive = DIST / f"dsh-plugin-photomind-{version}.tgz"
        with tarfile.open(archive) as package:
            if sorted(package.getnames()) != sorted("package/" + p for p in paths):
                raise SystemExit("Unexpected npm package contents")
    else:
        archive = DIST / f"photomind-{platform}-{version}.zip"
        with ZipFile(archive, "w") as output:
            for path in paths:
                output.writestr(ZipInfo(path), (base / path).read_bytes(), ZIP_DEFLATED)
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    archive.with_name(archive.name + ".sha256").write_text(f"{digest}  {archive.name}\n")
    print(archive.name, digest)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sync", action="store_true", help="refresh tracked copies only")
    parser.add_argument("--platform", choices=CLIENTS)
    args = parser.parse_args()
    for platform in [args.platform] if args.platform else CLIENTS:
        if args.sync:
            files(platform, sync=True)
        else:
            build(platform)
