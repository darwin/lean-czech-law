#!/usr/bin/env python3
"""Overi odkaz na zruseny strop ve vsech znenich mezi dvema daty manifestu."""

import json
from pathlib import Path

from law_text import BONUS_INDEX
from source_batch import manifest

SOURCES = Path(__file__).resolve().parents[1] / "sources" / "esbirka"
OLD_CAP = "maximálně však do výše 60 300 Kč ročně"
ORPHAN = "maximální výše daňového bonusu podle odstavce 3 zůstává zachována"
AFTER = ("(3) Je-li nárok poplatníka na daňové zvýhodnění podle odstavce 1 vyšší než daň vypočtená "
         "podle § 16 snížená o slevy na dani podle § 35 a 35ba, je vzniklý rozdíl daňovým bonusem. "
         "Poplatník může daňový bonus uplatnit, pokud jeho výše činí alespoň 100 Kč.")


def main():
    selection = manifest()["bonusHistory"]
    index = json.loads((SOURCES / BONUS_INDEX).read_text(encoding="utf-8"))
    versions = index["versions"]
    if (len(versions) != selection["versions"] or min(versions) != selection["from"]
            or max(versions) != selection["through"] or index["paths"] != selection["paths"]):
        raise SystemExit("Nesouhlasi rozsah historicke kontroly")
    for version, ids in sorted(versions.items()):
        p3, p7 = (index["texts"][fid] for fid in ids)
        before = version < "2021-01-01"
        if ORPHAN not in p7 or not (OLD_CAP in p3 if before else p3 == AFTER):
            raise SystemExit(f"{version}: zmena § 35c odst. 3 nebo 7")
        full = SOURCES / selection["act"].replace("/", "-") / (version + ".jsonl")
        if full.exists():
            with full.open(encoding="utf-8") as file:
                rows = {r["path"]: r["text"] for r in map(json.loads, file)}
            if [rows[path] for path in index["paths"]] != [p3, p7]:
                raise SystemExit(f"{version}: index nesouhlasi s uplnym znenim")
    print(f"Overeno {len(versions)} zneni § 35c: {', '.join(sorted(versions))}")


if __name__ == "__main__":
    main()
