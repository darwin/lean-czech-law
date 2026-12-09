#!/usr/bin/env python3
"""Vypise podle relativni cesty ELI uzel zneni vcetne jeho potomku.

Kdyz nektera cesta ve zneni chybi, nevypise nic a skonci chybou se vsemi chybejicimi cestami.
"""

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
        output, missing = [], []
        for path in args.paths:
            matches = [r for r in rows if r["path"] == path or r["path"].startswith(path + "/")]
            if not matches:
                missing.append(path)
            output.extend(f"{r['path'].removeprefix('norma/')} | {r['text']}" for r in matches if r["text"])
    except (OSError, ValueError, KeyError) as error:
        parser.exit(1, f"{args.file}: {error}\n")
    if missing:
        parser.exit(1, "".join(f"{args.file}: cesta ELI {path!r} ve zneni chybi\n" for path in missing))
    for line in output:
        print(line)


if __name__ == "__main__":
    main()
