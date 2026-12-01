"""Build and verify the debug-signed Android private alpha from the Windows checkpoint."""
import argparse
import hashlib
import json
import re
import shutil
import subprocess
import tempfile
from pathlib import Path
from zipfile import ZipFile

from build_closed_alpha import MOBILE_VERSIONS, ROOT, run

PACKAGE = "org.organometallica.lexifold"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--engine", default="godot_console")
    parser.add_argument("--sdk", type=Path, required=True)
    parser.add_argument("--build-tools", default="36.0.0")
    parser.add_argument("--emulator", action="store_true", help="build x86_64 for a test AVD only")
    parser.add_argument("--version", choices=MOBILE_VERSIONS, default=MOBILE_VERSIONS[-1])
    parser.add_argument("--source", type=Path)
    args = parser.parse_args()
    version = args.version
    version_code = version.rsplit(".", 1)[1]
    source_path = args.source or ROOT / "builds" / "distribution" / version / "SOURCE_CHECKPOINT_PRIVATE.zip"
    build_tools = args.sdk.resolve() / "build-tools" / args.build_tools
    aapt = build_tools / "aapt.exe"
    signer = build_tools / "apksigner.bat"
    if not all(tool.is_file() for tool in (aapt, signer)):
        parser.error(f"Android Build Tools are missing at {build_tools}")
    if not source_path.is_file():
        parser.error("Build the paired Windows snapshot with build_closed_alpha.py --mobile-pair or supply --source")

    abi = "x86_64" if args.emulator else "arm64-v8a"
    suffix = "x86_64" if args.emulator else "arm64"
    preset = "Android Emulator" if args.emulator else "Android Development"
    destination = (ROOT / "builds" / "m4a1" / "emulator-package" / version if args.emulator
                   else ROOT / "builds" / "distribution" / version / "android")
    if destination.exists():
        parser.error(f"Android distribution already exists: {destination}")
    destination.parent.mkdir(parents=True, exist_ok=True)
    staging_root = ROOT / ".local" / "android-staging"
    staging_root.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=staging_root, prefix="mobile-alpha-") as temporary:
        project = Path(temporary) / "project"
        with ZipFile(source_path) as source:
            metadata = json.loads(source.read("BUILD_INFO.json"))
            if metadata["version"] != version:
                parser.error(f"Expected the {version} source checkpoint")
            extract_checkpoint(source, project, metadata["source_tree_sha256"])

        engine = subprocess.check_output([args.engine, "--version"], text=True).strip()
        if engine != metadata["engine"]:
            parser.error(f"Checkpoint requires Godot {metadata['engine']}, found {engine}")
        metadata["platform"] = f"Android {abi}"
        (project / "data" / "alpha_build.json").write_text(json.dumps(metadata, indent=2) + "\n", encoding="utf-8")
        apk = Path(temporary) / f"Lexifold_{version}_Android_{suffix}.apk"
        run(args.engine, "--headless", "--editor", "--import", "--path", str(project))
        run(args.engine, "--headless", "--path", str(project), "--export-debug", preset, str(apk))
        badging = subprocess.check_output([aapt, "dump", "badging", apk], text=True)
        if f"name='{PACKAGE}'" not in badging or f"versionCode='{version_code}'" not in badging or f"versionName='{version}'" not in badging:
            raise RuntimeError("APK identity or version differs from the private alpha preset")
        if f"native-code: '{abi}'" not in badging or "android.permission.INTERNET" in badging:
            raise RuntimeError("APK architecture or offline permissions differ from the private alpha preset")
        if not re.search(r"targetSdkVersion:'36'", badging) or "sdkVersion:'24'" not in badging:
            raise RuntimeError("APK must use the pinned Android template's target SDK 36")
        signatures = subprocess.check_output([signer, "verify", "--verbose", "--print-certs", apk], text=True)
        with ZipFile(apk) as package:
            files = package.namelist()
            for asset in ("lexicon.txt", "alpha_build.json", "ascension_boons.json", "infinite_calibration.json"):
                if not any(name.endswith("/data/" + asset) for name in files):
                    raise RuntimeError(f"Missing offline resource: {asset}")
            if any(name.startswith(("assets/tests/", "assets/docs/", "assets/tools/")) for name in files):
                raise RuntimeError("Unexpected development content within the APK")
            if {name.split("/")[1] for name in files if name.startswith("lib/")} != {abi}:
                raise RuntimeError("The APK contains unexpected runtime ABIs")

        notices = Path(temporary) / "LICENSES.txt"
        run(args.engine, "--headless", "--path", str(project), "--script", "res://tools/alpha_notices.gd",
            "--", str(notices), "--presentation")
        digest = hashlib.sha256(apk.read_bytes()).hexdigest()
        destination.mkdir()
        for artifact in (apk, notices, project / "distribution" / "android-playtest" / "START_HERE.txt"):
            shutil.copy2(artifact, destination / artifact.name)
        (destination / "BUILD_INFO.json").write_text(json.dumps(metadata, indent=2) + "\n", encoding="utf-8")
        (destination / "VERIFY.txt").write_text(
            f"{apk.name}\n{apk.stat().st_size} bytes\nSHA-256 {digest}\n\n{badging}\n{signatures}",
            encoding="utf-8",
        )
        print(f"{destination / apk.name}\nSHA-256 {digest}")


def extract_checkpoint(source, project, expected_digest):
    hashed = hashlib.sha256()
    for name in sorted(source.namelist()):
        if name == "BUILD_INFO.json":
            continue
        path = (project / name).resolve()
        if not path.is_relative_to(project.resolve()):
            raise ValueError("Invalid private checkpoint path")
        data = source.read(name)
        hashed.update(name.encode() + b"\0" + hashlib.sha256(data).digest())
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    if hashed.hexdigest() != expected_digest:
        raise ValueError("Private source checkpoint digest mismatch")


if __name__ == "__main__":
    main()
