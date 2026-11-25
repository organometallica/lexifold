"""Build a local, immutable closed-alpha ZIP and private source checkpoint."""
import argparse
import hashlib
import json
import subprocess
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VERSION = "0.1.0-alpha.1"
PACKAGE = f"Lexifold-{VERSION}-Windows-x64"
INPUTS = {"project.godot", "export_presets.cfg"}
INPUT_DIRS = {"data", "scenes", "scripts"}


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=False)


def checkpoint():
    unique = set(git("ls-files", "-z", "--cached", "--others", "--exclude-standard").split(b"\0"))
    entries = sorted(path.decode("utf-8") for path in unique if path)
    hashed = hashlib.sha256()
    payload = {}
    for name in entries:
        path = Path(name)
        if name in INPUTS or path.parts[0] in INPUT_DIRS or name in {
            "distribution/closed-alpha/START_HERE.txt",
            "distribution/closed-alpha/PLAYTEST_FEEDBACK.txt",
            "distribution/closed-alpha/KNOWN_ISSUES.txt",
            "tools/alpha_notices.gd",
            "tools/build_closed_alpha.py",
        }:
            if (ROOT / path).is_file():
                contents = (ROOT / path).read_bytes()
                payload[name] = contents
                hashed.update(name.encode() + b"\0" + hashlib.sha256(contents).digest())
    return payload, hashed.hexdigest()


def run(engine, *args):
    subprocess.run([engine, *args], cwd=ROOT, check=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--engine", default="godot_console")
    parser.add_argument("--source", type=Path, help="rebuild from a private SOURCE ZIP checkpoint")
    config = parser.parse_args()
    runtime = subprocess.check_output([config.engine, "--version"], text=True).strip()
    if runtime != "4.7.2.stable.official.ed1daf0bf":
        parser.error(f"expected the verified Godot 4.7.2 executable, got {runtime}")

    if config.source:
        with zipfile.ZipFile(config.source) as source_zip:
            info = json.loads(source_zip.read("BUILD_INFO.json"))
            payload = {name: source_zip.read(name) for name in source_zip.namelist() if name != "BUILD_INFO.json"}
    else:
        payload, digest = checkpoint()
        info = {"version": VERSION, "source": git("rev-parse", "HEAD").decode().strip(),
                "source_tree_sha256": digest, "engine": runtime, "platform": "Windows x64"}
    destination = ROOT / "builds" / "distribution" / VERSION
    if destination.exists():
        parser.error(f"release directory already exists: {destination}")
    destination.mkdir(parents=True)
    staging = destination / "_build_project"
    for name, contents in payload.items():
        path = (staging / name).resolve()
        if not path.is_relative_to(staging.resolve()):
            parser.error("invalid checkpoint path")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(contents)
    metadata = json.dumps(info, indent=2, sort_keys=True) + "\n"
    (staging / "data" / "alpha_build.json").write_text(metadata, encoding="utf-8")
    with zipfile.ZipFile(destination / "SOURCE_CHECKPOINT_PRIVATE.zip", "w", zipfile.ZIP_DEFLATED) as source_zip:
        source_zip.writestr("BUILD_INFO.json", metadata)
        for name, contents in payload.items():
            source_zip.writestr(name, contents)
    run(config.engine, "--headless", "--editor", "--import", "--path", str(staging))
    exe = destination / "Lexifold.exe"
    run(config.engine, "--headless", "--path", str(staging), "--export-release", "Windows Closed Alpha", str(exe))
    license_path = destination / "LICENSES.txt"
    run(config.engine, "--headless", "--path", str(staging), "--script", "res://tools/alpha_notices.gd", "--", str(license_path))
    with zipfile.ZipFile(destination / f"{PACKAGE}.zip", "w", zipfile.ZIP_DEFLATED) as package:
        package.write(exe, "Lexifold.exe")
        package.write(license_path, "LICENSES.txt")
        for name in ("START_HERE.txt", "PLAYTEST_FEEDBACK.txt", "KNOWN_ISSUES.txt"):
            package.writestr(name, payload[f"distribution/closed-alpha/{name}"])
        package.writestr("BUILD_INFO.json", metadata)


if __name__ == "__main__":
    main()
