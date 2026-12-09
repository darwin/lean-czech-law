#!/usr/bin/env python3
"""Prevede extrahovane fragmenty (vystup esel_extract.py) na text zneni v sources/esbirka/.

Pro kazde vybrane zneni zapise:
- `<predpis>/<zneni>.jsonl` — jeden radek na uzel: ELI cesta uvnitr dokumentu
  (`norma/cast_1/par_16/odst_1/pism_a`), typ uzlu a cisty text bez HTML,
- `<predpis>/<zneni>.md` — citelny prepis s ELI cestou u kazdeho uzlu.

Pouziti: law_text.py <adresar s extrakci> <cilovy adresar> [<predpis>_<zneni> ...]
Bez vyctu zneni prevede vychozi sadu ZNENI nize.
"""

import html
import json
import os
import re
import shutil
import sys
from pathlib import Path
from source_batch import output_directory

# zneni, ktera model a report potrebuji: zakon o danich z prijmu pro rok 2026, prvni
# zneni 2027, dvojice zneni kolem 1. 1. 2021 (nalez v § 35c), danovy rad (zaokrouhleni),
# zakony o pojistnem (prumerna mzda, faze 2) a obe narizeni s parametry pro rok 2026
ZNENI = [
    "sb-1992-586_2020-11-03",
    "sb-1992-586_2021-01-01",
    "sb-1992-586_2026-01-01",
    "sb-1992-586_2026-08-01",
    "sb-1992-586_2027-01-01",
    "sb-2009-280_2026-01-01",
    "sb-1992-589_2026-01-01",
    "sb-1992-589_2026-11-01",
    "sb-1992-592_2026-11-01",
    "sb-2025-356_0000-00-00",
    "sb-2026-180_2027-01-01",
    "sb-2025-360_2027-01-01",
    "sb-2020-386_2021-01-01",
    "sb-2022-128_2025-02-11",
    "sb-2025-365_2026-01-01",
]

# predpisy bez zneni (sdeleni) maji v exportu datum 0000-00-00; vystupni soubor
# dostane datum ucinnosti z metadat e-Sbirky (006PravniAktMetadata, datum-ucinnosti-od)
EFFECTIVE = {
    "sb-2025-356_0000-00-00": "2025-09-24",
}

# uzly s textem zakona; virtualni a prefixove uzly se vynechaji
SKIP_TYPES = {"Virtual_Document", "Virtual_Prefix", "Virtual_Norma", "Virtual_Postfix",
              "Virtual_Prilohy", "Virtual_PPC"}

TAG = re.compile(r"<[^>]+>")
SPACE = re.compile(r"\s+")


def clean(text):
    if text is None:
        return ""
    return SPACE.sub(" ", html.unescape(TAG.sub("", text))).strip()


def convert(src_dir, dst_dir, name):
    rows = [json.loads(line) for line in open(os.path.join(src_dir, name + ".jsonl"), encoding="utf-8")]
    out = []
    for r in rows:
        if r["type"] in SKIP_TYPES:
            continue
        eli = r["eli"] or ""
        path = eli.split("/dokument/", 1)[1] if "/dokument/" in eli else ""
        out.append({"path": path, "type": r["type"], "text": clean(r["text"])})
    act, version = name.split("_", 1)
    version = EFFECTIVE.get(name, version)
    act_dir = os.path.join(dst_dir, act)
    os.makedirs(act_dir, exist_ok=True)
    with open(os.path.join(act_dir, version + ".jsonl"), "w", encoding="utf-8") as f:
        for o in out:
            f.write(json.dumps(o, ensure_ascii=False) + "\n")
    with open(os.path.join(act_dir, version + ".md"), "w", encoding="utf-8") as f:
        f.write(f"<!-- vygenerovano tools/law_text.py z otevrenych dat e-Sbirky, needitovat -->\n\n")
        for o in out:
            if not o["text"]:
                continue
            if o["type"] == "Paragraf":
                f.write(f"\n## {o['text']}\n\n")
            elif o["type"] in ("Cast", "Hlava", "Dil"):
                f.write(f"\n# {o['text']}\n\n")
            else:
                f.write(f"`{o['path']}` {o['text']}\n\n")
    return len(out)


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    src, dst = sys.argv[1], sys.argv[2]
    names = sys.argv[3:] or ZNENI
    with output_directory(dst) as stage:
        if sys.argv[3:] and Path(dst).exists():
            shutil.copytree(dst, stage, dirs_exist_ok=True)
        for name in names:
            count = convert(src, stage, name)
            if not count:
                raise ValueError(f"Prazdne zneni {name}")
            print(f"{name}: {count} uzlu")


if __name__ == "__main__":
    main()
