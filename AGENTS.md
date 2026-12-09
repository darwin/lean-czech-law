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
  commit messages podle sekce Commity.

## Commity

**Formát:** `<scope>: <popis>` na prvním řádku, bez conventional-commits prefixů (`feat:`, `fix:`, …).
Scope je oblast repa, ne typ změny.

- **Popis** česky **bez diakritiky**, malé počáteční písmeno, bez tečky na konci, do 72 znaků celého řádku.
  Zkratky a vlastní jména drží přirozené psaní (`DPFO`, `CLI`, `Lean`, `JSON`). Jediný povolený ne-ASCII znak
  je `§`. Rozkazovací způsob jako dosud (`over rozsah mesicu`, `pridej vetu o …`).
- **Scope** je lowercase slug podle tabulky níže. Víc oblastí spoj `+` (`dpfo+cli: …`); bez scope jen
  výjimečně u změny napříč celým repem.

  | scope | oblast |
  | --- | --- |
  | `dpfo` | model DPFO v `CzLaw/Zdp/Dpfo/` (pravidla, věty, skoky, citace) |
  | `danovy-rad` | `CzLaw/DanovyRad.lean` |
  | `czlaw` | společné moduly `CzLaw/Basic.lean`, `CzLaw/Quote.lean`, kořen `CzLaw.lean` |
  | `cli` | `Main.lean` a příklady v `examples/` |
  | `tools` | skripty v `tools/` (nebo přímo název skriptu, např. `check-quotes`) |
  | `sources` | texty předpisů v `sources/esbirka/` |
  | `docs` | `README.md`, `doc/`, `AGENTS.md` |
  | `build` | `lakefile.toml`, `lean-toolchain`, `lake-manifest.json`, `justfile`, CI |

  Nový předpis nebo téma dostane scope podle svého adresáře (`dppo`, `pojistne`).
- **Tělo — proč, ne co.** Netriviální commit nese za prázdným řádkem krátké zdůvodnění česky bez diakritiky:
  ustanovení zákona (`§ 15 odst. 4`), výkladová otázka, nález z revize, chybný scénář. Triviální commit (překlep,
  přesun) tělo nepotřebuje. Trailery (`Revize: …`, `Co-Authored-By: …`) patří až na konec těla.
- **Jeden commit, jeden logický celek.** Oprava nad rámec úkolu jde do vlastního commitu. Commit nesmí
  rozbít `just check`.
- **Commituj jen explicitní cesty** (`git commit -- <cesty>` nebo `git add <cesty>`), nikdy `git add -A` ani
  `git commit -a`: v repu může souběžně pracovat víc agentů.
- **Žádná osobní data** v popisu ani těle (viz Pravidla). Repo je veřejné.
- **Nepushuj bez výslovné žádosti.** Historie na GitHubu se nepřepisuje.

## Příkazy

- `lake build` — sestaví model a ověří všechny věty.
- `just check` — build + kontrola citací + regresní scénáře.
- `just sources` — znovu vytáhne znění do `sources/esbirka/` z exportů e-Sbírky (`tools/esel_extract.py`, exporty do `.tmp/…/.bulk`).
