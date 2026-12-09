#!/usr/bin/env python3
"""Vypise podstrom zneni: law_show.py <zneni.jsonl> <prefix cesty> [...]"""
import json, sys
rows = [json.loads(l) for l in open(sys.argv[1], encoding="utf-8")]
for pref in sys.argv[2:]:
    for r in rows:
        if r["path"] == pref or r["path"].startswith(pref + "/"):
            if r["text"]:
                print(r["path"].replace("norma/", ""), "|", r["text"])
