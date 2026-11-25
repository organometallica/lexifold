"""Generate the offline US-English lexicon from the official SCOWL ZIP."""
import argparse
import hashlib
import json
import re
from pathlib import Path
from zipfile import ZipFile

SOURCE_SHA256 = "dc3435e1cb56f3394aea91b5d2ab5d10d80c98bc7dd88c3fccb7348f6ab913a0"
SOURCE_URL = ("https://sourceforge.net/projects/wordlist/files/SCOWL/2020.12.07/"
              "scowl-2020.12.07.zip/download")
ROOT = Path(__file__).resolve().parents[1]
WORD_FILES = re.compile(r"final/(english|american)-words\.(10|20|35|40|50|55|60)")


def generate(archive: Path) -> None:
    if hashlib.sha256(archive.read_bytes()).hexdigest() != SOURCE_SHA256:
        raise ValueError("Unexpected SCOWL archive hash")
    with ZipFile(archive) as scowl:
        def lines(name: str) -> list[str]:
            return scowl.read(name).decode("latin-1").splitlines()

        excluded = set()
        for name in ("misc/offensive.1", "misc/offensive.2"):
            for word in lines(name):
                if re.fullmatch(r"[A-Za-z]+", word):
                    face = word.lower()
                    excluded.update((face, face + "s", face + "es"))
                    if face.endswith("y"):
                        excluded.add(face[:-1] + "ies")
        # Leave proper-name, upper-case, abbreviation and contraction categories out.
        words = {
            word.upper() for name in scowl.namelist() if WORD_FILES.fullmatch(name)
            for word in lines(name)
            if re.fullmatch(r"[a-z]{2,}", word) and word not in excluded
        }
        license_path = ROOT / "data/licenses/SCOWL.txt"
        license_path.parent.mkdir(parents=True, exist_ok=True)
        license_path.write_bytes(scowl.read("Copyright").replace(b"\r\n", b"\n"))

    output = ("\n".join(sorted(words)) + "\n").encode("ascii")
    (ROOT / "data/lexicon.txt").write_bytes(output)
    manifest = {
        "version": 1, "source": "SCOWL 2020.12.07", "source_url": SOURCE_URL,
        "source_sha256": SOURCE_SHA256, "sha256": hashlib.sha256(output).hexdigest(),
        "word_count": len(words), "license": "licenses/SCOWL.txt",
        "generator": "tools/generate_lexicon.py",
    }
    (ROOT / "data/lexicon_manifest.json").write_bytes(
        (json.dumps(manifest, indent=2) + "\n").encode("ascii")
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    generate(parser.parse_args().archive)
