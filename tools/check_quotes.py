#!/usr/bin/env python3
"""Overi citace ze vsech CzLaw/**/Quotes.lean proti textu zneni v sources/esbirka/.

Pro kazdou citaci kontroluje, ze
1. soubor zneni existuje (`source` = `<predpis>_<zneni>` -> `sources/esbirka/<predpis>/<zneni>.jsonl`) a obsahuje uzel `path`,
2. text uzlu obsahuje citaci doslova (po sjednoceni mezer),
3. definice `id` v CzLaw/**/*.lean existuje.
Nenulovy navratovy kod pri jakekoli chybe.
"""

import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
ENTRY = re.compile(r'⟨"([^"]*)", "([^"]*)", "([^"]*)",\s*"((?:[^"\\]|\\.)*)"⟩', re.S)
SPACE = re.compile(r"\s+")


def norm(s):
    return SPACE.sub(" ", s).strip()


def main():
    entries = []
    for q in sorted((ROOT / "CzLaw").rglob("Quotes.lean")):
        entries += ENTRY.findall(q.read_text(encoding="utf-8"))
    if not entries:
        sys.exit("v CzLaw/**/Quotes.lean nejsou zadne citace")
    lean = "\n".join(p.read_text(encoding="utf-8") for p in (ROOT / "CzLaw").rglob("*.lean"))
    laws = {}
    errors = 0
    for ident, source, path, text in entries:
        if source not in laws:
            act, _, version = source.partition("_")
            f = ROOT / "sources" / "esbirka" / act / f"{version}.jsonl"
            if not f.exists():
                print(f"CHYBA {ident}: chybi zneni {f.name}")
                errors += 1
                laws[source] = {}
                continue
            laws[source] = {r["path"]: r["text"] for r in map(json.loads, f.open(encoding="utf-8"))}
        node = laws[source].get(path)
        if node is None:
            print(f"CHYBA {ident}: uzel {path} ve zneni {source} neexistuje")
            errors += 1
        elif norm(text) not in norm(node):
            print(f"CHYBA {ident}: citace neni v {source} {path}\n  citace: {text}\n  text:   {node[:300]}")
            errors += 1
        name = ident.split(".")[-1]
        if not re.search(rf"\b(def|theorem|abbrev|structure)\s+(\w+\.)?{re.escape(name)}\b|^\s+{re.escape(name)} :", lean, re.M):
            print(f"CHYBA {ident}: definice v CzLaw/**/*.lean neexistuje")
            errors += 1
    print(f"citaci: {len(entries)}, chyb: {errors}")
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
