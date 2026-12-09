#!/usr/bin/env python3
"""Strojove overeni nalezu v textu zakona, o kterych mluvi report.

Nalez 1 — osirely odkaz v § 35c odst. 7: veta "maximalni vyse danoveho bonusu podle
odstavce 3 zustava zachovana" odkazuje na maximum, ktere § 35c odst. 3 od 1. 1. 2021
neobsahuje (posledni zneni s maximem je 2020-11-03).

Pouziti: findings.py   (cte sources/esbirka/sb-1992-586/*.jsonl, nenulovy kod, pokud nalez neplati)
"""

import json
import pathlib
import sys

ACT = pathlib.Path(__file__).resolve().parent.parent / "sources" / "esbirka" / "sb-1992-586"
P3 = "norma/cast_3/par_35c/odst_3"
P7 = "norma/cast_3/par_35c/odst_7"
ORPHAN = "maximální výše daňového bonusu podle odstavce 3 zůstává zachována"


def load(version):
    f = ACT / f"{version}.jsonl"
    return {r["path"]: r["text"] for r in map(json.loads, f.open(encoding="utf-8"))}


def main():
    ok = True
    before, after = load("2020-11-03"), load("2021-01-01")
    print("§ 35c odst. 3 ve zneni 2020-11-03:", before[P3])
    print("§ 35c odst. 3 ve zneni 2021-01-01:", after[P3])
    ok &= "maximálně však do výše" in before[P3]
    ok &= "maxim" not in after[P3]
    for version in ("2021-01-01", "2026-08-01", "2027-01-01"):
        t = load(version)
        has_orphan = ORPHAN in t[P7]
        has_max = "maxim" in t[P3]
        print(f"{version}: odst. 7 odkazuje na maximum: {has_orphan}; odst. 3 maximum obsahuje: {has_max}")
        ok &= has_orphan and not has_max
    print("NALEZ PLATI" if ok else "NALEZ NEPLATI")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
