import Lean

/-!
# CzLaw.Quote — doslovna citace ustanoveni

Spolecna struktura pro citace vsech modelu v `CzLaw`. Citaci overuje
`tools/check_quotes.py` proti textu zneni v `sources/esbirka/` (soubor `<predpis>/<zneni>.jsonl`).
-/

namespace CzLaw

/-- Pravne vyznamna deklarace, pro kterou build vyzaduje aspon jednu citaci. -/
initialize lawRule : Lean.TagAttribute ← Lean.registerTagAttribute `law_rule "vyzaduje citaci predpisu"

structure Quote where
  /-- Definice v modelu, ktere se citace tyka. -/
  ids : List Lean.Name
  /-- Predpis a zneni: `sb-<rok>-<cislo>_<datum zneni>`, napr. `sb-1992-586_2026-08-01`. -/
  source : String
  /-- ELI cesta uzlu uvnitr dokumentu, napr. `norma/cast_1/par_16/odst_1/pism_a`. -/
  path : String
  /-- Doslovny usek textu (s diakritikou). -/
  text : String
  deriving Lean.ToJson, Inhabited

end CzLaw
