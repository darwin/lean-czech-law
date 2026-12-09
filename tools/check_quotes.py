#!/usr/bin/env python3
"""Overi citace z Leanu proti textum e-Sbirky a hodnoty ciselnych deklaraci proti citacim."""

from fractions import Fraction
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Cislo plati za hodnotu jen jako castka v Kc, procento, nasobek nebo desetinne cislo.
# Cisla paragrafu, odstavcu a roku se tak za hodnotu nepocitaji.
STATED = re.compile(r"(?<![\d,])(?:(\d{1,3}(?: \d{3})+|\d+)(?= ?Kč| ?%|násob)|(\d+,\d+)(?![\d,]))")
# Nasobky, ktere predpis pise slovem.
WORDS = {"šestinásob": 6}
# Druhy citaci podle CzLaw.QuoteKind.
KINDS = ("rule", "input", "excluded")


def normalized(text):
    return " ".join(text.split())


def stated_values(text):
    """Vrati cisla, ktera text uvadi jako castku, procento, nasobek nebo desetinne cislo."""
    text = normalized(text)
    values = {Fraction(number) for word, number in WORDS.items() if word in text}
    for whole, decimal in STATED.findall(text):
        values.add(Fraction((whole or decimal).replace(" ", "").replace(",", ".")))
    return values


def value_errors(quotes, values):
    """Kazda hodnota ciselne deklarace musi stat aspon v jedne citaci druhu rule teto deklarace."""
    errors = []
    for name, numbers in sorted(values.items()):
        stated = set()
        for quote in quotes:
            if name in quote["ids"] and quote["kind"] == "rule":
                stated |= stated_values(quote["text"])
        for number in numbers:
            if Fraction(number) not in stated:
                errors.append(f"{name}: hodnota {number} nestoji v zadne citaci druhu rule teto deklarace")
    return errors


def main():
    data = json.loads(subprocess.check_output(["lake", "exe", "lawQuotes"], cwd=ROOT, text=True))
    entries, values = data["quotes"], data["values"]
    if not entries or not values:
        raise SystemExit("V modelu chybi citace nebo ciselne hodnoty")
    laws = {}
    errors = []
    for q in entries:
        source = q["source"]
        if source not in laws:
            act, version = source.split("_")
            path = ROOT / "sources" / "esbirka" / act / (version + ".jsonl")
            with path.open(encoding="utf-8") as file:
                laws[source] = {r["path"]: normalized(r["text"]) for r in map(json.loads, file)}
        node = laws[source].get(q["path"])
        excerpt = normalized(q["text"])
        if not excerpt or node is None or excerpt not in node or q["kind"] not in KINDS:
            errors.append(f"{q['ids']}: {source} {q['path']} — {q['text']}")
    errors += value_errors(entries, values)
    if errors:
        raise SystemExit("\n".join(errors))
    declarations = {name for q in entries for name in q["ids"]}
    kinds = [sum(q["kind"] == kind for q in entries) for kind in KINDS]
    amounts = sum(len(numbers) for numbers in values.values())
    print(f"Overeno {len(entries)} citaci pro {len(declarations)} deklaraci: {kinds[0]} opor pravidel, "
          f"{kinds[1]} podminek vstupu, {kinds[2]} mimo model. Overeno {amounts} ciselnych hodnot.")


if __name__ == "__main__":
    main()
