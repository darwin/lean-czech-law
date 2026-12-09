# AGENTS.md — lean-czech-law

České právo jako formální model v Lean 4, zatím daň z příjmů fyzických osob (zákon č. 586/1992 Sb.): výpočet daně jako
spustitelná funkce, vlastnosti zákona jako věty ověřené jádrem Leanu a doslovné citace ustanovení strojově
kontrolované proti otevřeným datům e-Sbírky. Co projekt umí a kde jsou hranice, drží [README.md](README.md).

## Pravidla

- **Struktura `CzLaw/<předpis>/<téma>/`.** Kořen `CzLaw` je české právo, pod ním předpis podle zažité
  zkratky (`Zdp` = 586/1992 Sb., `DanovyRad` = 280/2009 Sb.) a pod ním téma (`Zdp/Dpfo`). Jmenný prostor
  kopíruje cestu (`CzLaw.Zdp.Dpfo`); společné věci (peníze, citace) leží přímo v `CzLaw/`. Názvy modulů
  UpperCamelCase podle konvence Leanu.
- **Každé ustanovení v modelu nese citaci.** Definice má v doc-komentáři odkaz na paragraf (`§ 16 odst. 1`)
  a v `Quotes.lean` svého tématu doslovný úryvek; `tools/check_quotes.py` ho ověří proti textu
  znění v `sources/esbirka/`. Úryvek, který v textu není, je chyba buildu (`just check`).
- **Interpretace a zjednodušení se nepřikrývají.** Kde model zákon zužuje nebo vykládá, stojí to v komentáři
  jako `-- MODEL:` a v README v sekci Hranice modelu. Otevřené výkladové otázky patří do `doc/otazky.md`.
- **Parametry roku** (průměrná mzda, minimální mzda) mají vlastní citaci prováděcího předpisu.
- **Žádná osobní data v repu.** Repo je určené ke zveřejnění a nese jen syntetické scénáře. Soubor se
  skutečnými částkami drží uživatel mimo repo a nástroji ho předává cestou (`lake exe dpfo <soubor.json>`);
  do repa, commitů ani reportů se jeho obsah nepropisuje.
- **Identifikátory anglicky, komentáře v kódu česky bez diakritiky** (Lean doc-komentáře, Python docstringy
  i řádkové komentáře). Doslovné citace zákona v `Quotes.lean` zůstávají
  s diakritikou, protože se porovnávají s oficiálním textem. Dokumentace a report česky s diakritikou;
  commit messages česky bez diakritiky, malé písmeno, bez tečky.

## Příkazy

- `lake build` — sestaví model a ověří všechny věty.
- `just check` — build + kontrola citací + regresní scénáře.
- `just sources` — znovu vytáhne znění do `sources/esbirka/` z exportů e-Sbírky (`tools/esel_extract.py`, exporty do `.tmp/…/.bulk`).
