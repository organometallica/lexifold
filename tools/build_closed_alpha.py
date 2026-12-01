"""Build a local, immutable closed-alpha ZIP and private source checkpoint."""
import argparse
import hashlib
import json
import subprocess
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VERSION = "0.1.0-alpha.1"
INPUTS = {"project.godot", "export_presets.cfg"}
INPUT_DIRS = {"data", "scenes", "scripts"}
MOBILE_VERSIONS = ("0.1.0-alpha.9", "0.1.0-alpha.10", "0.1.0-alpha.11")


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=False)


def checkpoint(feedback=False):
    unique = set(git("ls-files", "-z", "--cached", "--others", "--exclude-standard").split(b"\0"))
    entries = sorted(path.decode("utf-8") for path in unique if path)
    hashed = hashlib.sha256()
    payload = {}
    for name in entries:
        path = Path(name)
        if name in INPUTS or path.parts[0] in INPUT_DIRS or (
            feedback and (name.startswith(("assets/branding/", "assets/music/", "distribution/feedback-playtest/", "distribution/xp-playtest/", "distribution/records-playtest/", "distribution/feature-freeze/", "distribution/ascension/", "distribution/ascension-calibration/", "distribution/android-playtest/")))
        ) or name in {
            "distribution/closed-alpha/START_HERE.txt",
            "distribution/closed-alpha/PLAYTEST_FEEDBACK.txt",
            "distribution/closed-alpha/KNOWN_ISSUES.txt",
            "tools/alpha_notices.gd",
            "tools/build_android.py",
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
    parser.add_argument("--feedback", action="store_true", help="build alpha.3 with the feedback playtest preset")
    parser.add_argument("--xp", action="store_true", help="build alpha.4 XP playtest")
    parser.add_argument("--records", action="store_true", help="build alpha.5 records playtest")
    parser.add_argument("--freeze", action="store_true", help="build alpha.6 feature-frozen playtest")
    parser.add_argument("--ascension", action="store_true", help="build alpha.7 Ascension playtest")
    parser.add_argument("--calibration", action="store_true", help="build alpha.8 Ascension calibration")
    parser.add_argument("--mobile-pair", action="store_true", help="build the current Windows mobile comparison build")
    parser.add_argument("--source", type=Path, help="rebuild from a private SOURCE ZIP checkpoint")
    config = parser.parse_args()
    runtime = subprocess.check_output([config.engine, "--version"], text=True).strip()
    if runtime != "4.7.2.stable.official.ed1daf0bf":
        parser.error(f"expected the verified Godot 4.7.2 executable, got {runtime}")

    version = (MOBILE_VERSIONS[-1] if config.mobile_pair else "0.1.0-alpha.8" if config.calibration else "0.1.0-alpha.7" if config.ascension else "0.1.0-alpha.6" if config.freeze else "0.1.0-alpha.5" if config.records else "0.1.0-alpha.4" if config.xp else
               "0.1.0-alpha.3" if config.feedback else VERSION)
    if config.source:
        with zipfile.ZipFile(config.source) as source_zip:
            info = json.loads(source_zip.read("BUILD_INFO.json"))
            payload = {name: source_zip.read(name) for name in source_zip.namelist() if name != "BUILD_INFO.json"}
    else:
        payload, digest = checkpoint(config.feedback or config.xp or config.records or config.freeze or config.ascension or config.calibration or config.mobile_pair)
        info = {"version": version, "source": git("rev-parse", "HEAD").decode().strip(),
                "source_tree_sha256": digest, "engine": runtime, "platform": "Windows x64"}
    version = info["version"]
    if version not in (VERSION, "0.1.0-alpha.3", "0.1.0-alpha.4", "0.1.0-alpha.5", "0.1.0-alpha.6", "0.1.0-alpha.7", "0.1.0-alpha.8", *MOBILE_VERSIONS):
        parser.error("unsupported checkpoint version")
    feedback = version != VERSION
    destination = ROOT / "builds" / "distribution" / version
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
    preset = {**dict.fromkeys(MOBILE_VERSIONS, "Windows Mobile Comparison"), "0.1.0-alpha.8": "Windows Ascension Calibration", "0.1.0-alpha.7": "Windows Ascension", "0.1.0-alpha.6": "Windows Feature Freeze", "0.1.0-alpha.5": "Windows Records Playtest", "0.1.0-alpha.4": "Windows XP Playtest", "0.1.0-alpha.3": "Windows Feedback Playtest"}.get(version, "Windows Closed Alpha")
    run(config.engine, "--headless", "--path", str(staging), "--export-release", preset, str(exe))
    license_path = destination / "LICENSES.txt"
    notices_flags = ["--presentation"] if feedback else []
    run(config.engine, "--headless", "--path", str(staging), "--script", "res://tools/alpha_notices.gd",
        "--", str(license_path), *notices_flags)
    with zipfile.ZipFile(destination / f"Lexifold-{version}-Windows-x64.zip", "w", zipfile.ZIP_DEFLATED) as package:
        package.write(exe, "Lexifold.exe")
        package.write(license_path, "LICENSES.txt")
        for name in ("START_HERE.txt", "PLAYTEST_FEEDBACK.txt", "KNOWN_ISSUES.txt"):
            folder = {**dict.fromkeys(MOBILE_VERSIONS, "ascension-calibration"), "0.1.0-alpha.8": "ascension-calibration", "0.1.0-alpha.7": "ascension", "0.1.0-alpha.6": "feature-freeze", "0.1.0-alpha.5": "records-playtest", "0.1.0-alpha.4": "xp-playtest"}.get(version, "feedback-playtest")
            material = f"distribution/{folder}/{name}"
            legacy = f"distribution/closed-alpha/{name}"
            contents = payload.get(material, payload[legacy])
            if version in MOBILE_VERSIONS:
                contents = contents.replace(b"0.1.0-alpha.8", version.encode())
            package.writestr(name, contents)
        package.writestr("BUILD_INFO.json", metadata)


if __name__ == "__main__":
    main()
