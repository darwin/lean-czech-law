#!/usr/bin/env python3
"""Overi skutecnou hodnotu seznamu citaci z Leanu proti textum e-Sbirky."""

import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main():
    data = subprocess.check_output(["lake", "exe", "lawQuotes"], cwd=ROOT, text=True)
    entries = json.loads(data)
    if not entries:
        raise SystemExit("V modelu chybi citace")
    laws = {}
    errors = []
    for q in entries:
        source = q["source"]
        if source not in laws:
            act, version = source.split("_")
            path = ROOT / "sources" / "esbirka" / act / (version + ".jsonl")
            with path.open(encoding="utf-8") as file:
                laws[source] = {r["path"]: " ".join(r["text"].split()) for r in map(json.loads, file)}
        node = laws[source].get(q["path"])
        excerpt = " ".join(q["text"].split())
        if not excerpt or node is None or excerpt not in node:
            errors.append(f"{q['ids']}: {source} {q['path']} — {q['text']}")
    if errors:
        raise SystemExit("\n".join(errors))
    declarations = {name for q in entries for name in q["ids"]}
    print(f"Overeno {len(entries)} citaci pro {len(declarations)} deklaraci.")


if __name__ == "__main__":
    main()
