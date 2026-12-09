#!/usr/bin/env python3
"""Vytahne vybrane predpisy z exportu otevrenych dat e-Sbirky (opendata.eselpoint.cz).

Kazdy export je jeden formatovany JSON dokument: {"položky": [ {...}, {...} ]}.
Polozky nejvyssi urovne zacinaji radkem "{" a konci "}" nebo "}," ve sloupci 0,
takze je cteme proudove po radcich a gigabajty nedrzime v pameti.

Pruchod 1 (003PravniAktZneniFragment): ponecha fragmenty zneni, jejichz IRI patri
nekteremu z pozadovanych predpisu (prefix "esel-esb:eli/cz/sb/<rok>/<cislo>/").
Pruchod 2 (004PravniAktFragment): doplni text odkazovanych fragmentu.

Vystup: jeden JSONL soubor na predpis a datum zneni ve vystupnim adresari.
"""

import argparse
import gzip
import json
import os
import sys
from collections import defaultdict


def items(path, keep=None):
    """Proudove vraci polozky exportu. `keep(iri)` umozni preskocit polozku
    jeste pred parsovanim JSONu (IRI je na zacatku polozky)."""
    buf = []
    inside = False
    skip = False
    in_list = False  # i samotny dokument zacina "{" ve sloupci 0
    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            if not in_list:
                in_list = line.startswith('"položky"')
                continue
            if not inside:
                if line.startswith("{") and line.strip() == "{":
                    inside = True
                    buf = [line]
                continue
            if line.startswith("}"):
                inside = False
                if skip:
                    skip = False
                    continue
                buf.append(line)
                text = "".join(buf).rstrip().rstrip(",")
                yield json.loads(text)
                continue
            if skip:
                continue
            if keep is not None and line.startswith('  "iri" : "'):
                if not keep(line[len('  "iri" : "'):].rstrip().rstrip(',').strip('"')):
                    skip = True
                    buf = []
                    continue
            buf.append(line)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--bulk", required=True, help="adresar se stazenymi exporty *.json.gz")
    ap.add_argument("--out", required=True)
    ap.add_argument("--act", action="append", required=True, help="napr. sb/1992/586")
    ap.add_argument("--versions", default="", help="carkou oddeleny seznam dat zneni (vychozi: vsechna)")
    args = ap.parse_args()

    prefixes = {f"esel-esb:eli/cz/{a}/": a for a in args.act}
    keep_versions = set(v for v in args.versions.split(",") if v)

    rows = []  # radky fragmentu zneni
    needed = set()
    versions = defaultdict(int)
    n = 0
    pref_tuple = tuple(prefixes)
    for it in items(os.path.join(args.bulk, "003PravniAktZneniFragment.json.gz"),
                    keep=lambda iri: iri.startswith(pref_tuple)):
        n += 1
        if n % 2_000_000 == 0:
            print(f"003: {n} items, kept {len(rows)}", file=sys.stderr)
        iri = it.get("iri") or ""
        act = None
        for p, a in prefixes.items():
            if iri.startswith(p):
                act = a
                rest = iri[len(p):]
                break
        if act is None:
            continue
        version = rest.split("/", 1)[0]
        versions[(act, version)] += 1
        if keep_versions and version not in keep_versions:
            continue
        frag = it.get("právní-akt-fragment") or {}
        fid = frag.get("fragment-id")
        rows.append({
            "act": act,
            "version": version,
            "eli": it.get("znění-fragment-eli"),
            "parent": (it.get("znění-fragment-předek") or {}).get("iri"),
            "hier": it.get("znění-fragment-hierarchie"),
            "hierHex": it.get("znění-fragment-hierarchie-hex"),
            "citation": it.get("znění-fragment-citace-text"),
            "label": it.get("znění-fragment-označení-uzlu-text"),
            "effective": it.get("znění-fragment-odlišná-účinnost"),
            "fragmentId": fid,
            "refs": [
                {
                    "target": [t.get("iri") for t in (r.get("znění-fragment-cíl") or [])] if isinstance(r, dict) else r,
                }
                for r in (it.get("právní-akt-odkaz") or [])
            ],
        })
        if fid is not None:
            needed.add(fid)
    print(f"003 done: {n} items, kept {len(rows)}, fragments needed {len(needed)}", file=sys.stderr)

    texts = {}
    n = 0
    def want(iri):
        tail = iri.rsplit("/", 1)[-1]
        return tail.isdigit() and int(tail) in needed

    for it in items(os.path.join(args.bulk, "004PravniAktFragment.json.gz"), keep=want):
        n += 1
        fid = it.get("fragment-id")
        if fid in needed:
            texts[fid] = {
                "text": it.get("fragment-text"),
                "type": it.get("cis-esb-typ-fragmentu-položka"),
                "terms": it.get("cvs-definice-termínu") or [],
            }
    print(f"004 done: {n} items, texts {len(texts)}", file=sys.stderr)

    os.makedirs(args.out, exist_ok=True)
    by_file = defaultdict(list)
    for r in rows:
        t = texts.get(r["fragmentId"], {})
        r["text"] = t.get("text")
        r["type"] = t.get("type")
        r["terms"] = t.get("terms", [])
        by_file[(r["act"], r["version"])].append(r)
    for (act, version), rs in by_file.items():
        rs.sort(key=lambda r: r["hierHex"] or "")
        name = act.replace("/", "-") + "_" + version + ".jsonl"
        with open(os.path.join(args.out, name), "w", encoding="utf-8") as f:
            for r in rs:
                f.write(json.dumps(r, ensure_ascii=False) + "\n")
    with open(os.path.join(args.out, "versions.json"), "w", encoding="utf-8") as f:
        json.dump(sorted([{"act": a, "version": v, "fragments": c} for (a, v), c in versions.items()],
                         key=lambda x: (x["act"], x["version"])), f, ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main()
