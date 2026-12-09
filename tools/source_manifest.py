#!/usr/bin/env python3
"""Obnovi presne vydani exportu nebo z nej vytvori vsechna pozadovana zneni."""

import argparse
import hashlib
import shutil
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.request import urlopen

from esel_extract import extract, items
from law_text import convert, write_history
from source_batch import manifest, output_directory, version_key


def matches(path, entry):
    if not path.is_file() or path.stat().st_size != entry["bytes"]:
        return False
    digest = hashlib.sha256()
    with path.open("rb") as file:
        for chunk in iter(lambda: file.read(4 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest() == entry["sha256"]


def fetch(bulk, batch):
    bulk.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=bulk) as temp:
        for name, entry in batch["exports"].items():
            if matches(bulk / name, entry):
                continue
            path = Path(temp) / name
            with urlopen(entry["url"], timeout=120) as response, path.open("wb") as file:
                shutil.copyfileobj(response, file, 1 << 20)
            if not matches(path, entry):
                raise ValueError(f"{name}: server neposkytl vydani {batch['release']}, pouzijte archiv s danym SHA-256")
            subprocess.run(["gzip", "-t", path], check=True)
        for file in Path(temp).iterdir():
            file.replace(bulk / file.name)


def build(bulk, raw, target, batch):
    for name, entry in batch["exports"].items():
        if not matches(bulk / name, entry):
            raise ValueError(f"{name}: chybi overeny export z {batch['release']}")
    versions = {version_key(v): v for v in batch["versions"]}
    metadata = {"/eli/cz/" + a: v["effective"] for (a, d), v in versions.items() if d == "0000-00-00"}
    for row in items(bulk / "006PravniAktMetadata.json.gz"):
        eli = row["metadata-eli"]
        if eli in metadata and metadata[eli] == row["metadata-datum-účinnosti-od"]:
            del metadata[eli]
    if metadata:
        raise ValueError(f"Metadata nepotvrdila ucinnost: {metadata}")
    counts = {key: v["fragments"] for key, v in versions.items()}
    extract(bulk, raw, {act for act, _ in versions}, set(versions), counts, batch["bonusHistory"])
    with output_directory(target) as stage:
        write_history(raw, stage, batch["bonusHistory"])
        for (act, date), entry in versions.items():
            name = act.replace("/", "-") + "_" + date
            if not convert(raw, stage, name, entry["effective"]):
                raise ValueError(f"Prazdne zneni {name}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=["fetch", "build"])
    parser.add_argument("--bulk", type=Path, required=True)
    parser.add_argument("--raw", type=Path, default=Path(".tmp/esel/out"))
    parser.add_argument("--out", type=Path, default=Path("sources/esbirka"))
    args = parser.parse_args()
    batch = manifest()
    if args.command == "fetch":
        fetch(args.bulk, batch)
    else:
        build(args.bulk, args.raw, args.out, batch)


if __name__ == "__main__":
    main()
