#!/usr/bin/env python3
"""Prevede extrahovane fragmenty (vystup esel_extract.py) na text zneni v sources/esbirka/.

Pro kazde vybrane zneni zapise:
- `<predpis>/<zneni>.jsonl` — jeden radek na uzel: ELI cesta uvnitr dokumentu
  (`norma/cast_1/par_16/odst_1/pism_a`), typ uzlu a cisty text bez HTML,
- `<predpis>/<zneni>.md` — citelny prepis s ELI cestou u kazdeho uzlu.

Pouziti: law_text.py <adresar s extrakci> <cilovy adresar> [<predpis>_<zneni> ...]
Bez vyctu zneni prevede vsechna zneni z manifestu.
"""

import html
from html.parser import HTMLParser
import json
import os
import re
import shutil
import sys
from pathlib import Path
from source_batch import manifest, output_directory, version_key

# uzly s textem zakona; virtualni a prefixove uzly se vynechaji
SKIP_TYPES = {"Virtual_Document", "Virtual_Prefix", "Virtual_Norma", "Virtual_Postfix",
              "Virtual_Prilohy", "Virtual_PPC"}

TAG = re.compile(r"<[^>]+>")
SPACE = re.compile(r"\s+")


def clean(text):
    if text is None:
        return ""
    return SPACE.sub(" ", html.unescape(TAG.sub("", text))).strip()


class StructuredText(HTMLParser):
    """Textovy nahled s oddelenymi bunkami. Presny obsah nese pole markup."""

    def __init__(self):
        super().__init__()
        self.parts = []
        self.in_math = False

    def handle_starttag(self, tag, attrs):
        if tag == "math":
            self.parts.append("[MathML]")
            self.in_math = True
        elif tag == "br" and not self.in_math:
            self.parts.append(" ")

    def handle_endtag(self, tag):
        if tag == "math":
            self.in_math = False
        elif tag in ("td", "th"):
            self.parts.append(" | ")
        elif tag == "tr":
            self.parts.append("\n")

    def handle_data(self, data):
        if not self.in_math:
            self.parts.append(data)

    def lines(self):
        return "\n".join(SPACE.sub(" ", line).strip().removesuffix(" |")
                         for line in "".join(self.parts).strip().splitlines())


def convert(src_dir, dst_dir, name, effective=None):
    with (Path(src_dir) / (name + ".jsonl")).open(encoding="utf-8") as file:
        rows = [json.loads(line) for line in file]
    out = []
    for r in rows:
        if r["type"] in SKIP_TYPES:
            continue
        eli = r["eli"] or ""
        path = eli.split("/dokument/", 1)[1] if "/dokument/" in eli else ""
        row = {"path": path, "type": r["type"], "text": clean(r["text"])}
        markup = r["text"] or ""
        if re.search(r"<(?:math|table)\b", markup, re.I):
            parser = StructuredText()
            parser.feed(markup)
            parser.close()
            row.update(text=parser.lines(), markup=markup)
        if r["effective"]:
            row["effective"] = r["effective"]
        out.append(row)
    act, version = name.split("_", 1)
    version = effective or version
    act_dir = os.path.join(dst_dir, act)
    os.makedirs(act_dir, exist_ok=True)
    with open(os.path.join(act_dir, version + ".jsonl"), "w", encoding="utf-8") as f:
        for o in out:
            f.write(json.dumps(o, ensure_ascii=False) + "\n")
    with open(os.path.join(act_dir, version + ".md"), "w", encoding="utf-8") as f:
        f.write(f"<!-- vygenerovano tools/law_text.py z otevrenych dat e-Sbirky, needitovat -->\n\n")
        for o in out:
            if "effective" in o:
                f.write(f"`{o['path']}` · Odlišná účinnost: {o['effective']}\n\n")
            if "markup" in o:
                f.write(f"`{o['path']}`\n\n{o['markup']}\n\n")
                continue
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
    dates = {}
    for entry in manifest()["versions"]:
        act, version = version_key(entry)
        dates[act.replace("/", "-") + "_" + version] = entry["effective"]
    names = sys.argv[3:] or dates
    with output_directory(dst) as stage:
        if sys.argv[3:] and Path(dst).exists():
            shutil.copytree(dst, stage, dirs_exist_ok=True)
        for name in names:
            count = convert(src, stage, name, dates.get(name))
            if not count:
                raise ValueError(f"Prazdne zneni {name}")
            print(f"{name}: {count} uzlu")


if __name__ == "__main__":
    main()
