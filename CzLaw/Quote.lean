/-!
# CzLaw.Quote — doslovna citace ustanoveni

Spolecna struktura pro citace vsech modelu v `CzLaw`. Citaci overuje
`tools/check_quotes.py` proti textu zneni v `sources/esbirka/` (soubor `<predpis>/<zneni>.jsonl`).
-/

namespace CzLaw

structure Quote where
  /-- Definice v modelu, ktere se citace tyka. -/
  id : String
  /-- Predpis a zneni: `sb-<rok>-<cislo>_<datum zneni>`, napr. `sb-1992-586_2026-08-01`. -/
  source : String
  /-- ELI cesta uzlu uvnitr dokumentu, napr. `norma/cast_1/par_16/odst_1/pism_a`. -/
  path : String
  /-- Doslovny usek textu (s diakritikou). -/
  text : String

end CzLaw
