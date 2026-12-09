#!/usr/bin/env python3
"""Vypise podle relativni cesty ELI uzel zneni vcetne jeho potomku."""

import argparse
import json
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", type=Path, metavar="zneni.jsonl")
    parser.add_argument("paths", nargs="+", metavar="cesta")
    args = parser.parse_args()
    try:
        with args.file.open(encoding="utf-8") as file:
            rows = [json.loads(line) for line in file]
        output = []
        for path in args.paths:
            matches = [r for r in rows if r["path"] == path or r["path"].startswith(path + "/")]
            if not matches:
                parser.exit(1, f"{args.file}: cesta ELI {path!r} ve zneni chybi\n")
            output.extend(f"{r['path'].removeprefix('norma/')} | {r['text']}" for r in matches if r["text"])
    except (OSError, ValueError, KeyError) as error:
        parser.exit(1, f"{args.file}: {error}\n")
    for line in output:
        print(line)


if __name__ == "__main__":
    main()
