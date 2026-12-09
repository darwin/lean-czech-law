import Lean

/-!
# CzLaw.Quote — doslovna citace ustanoveni

Spolecna struktura pro citace vsech modelu v `CzLaw`. Citaci overuje
`tools/check_quotes.py` proti textu zneni v `sources/esbirka/` (soubor `<predpis>/<zneni>.jsonl`).
Tentyz skript overi, ze hodnota kazde ciselne deklarace `law_rule` v jeji citaci stoji. Hodnoty
mu preda `law_values%`. Druh citace (`QuoteKind`) oddeluje oporu pravidla od podminky vstupu
a od ustanoveni mimo model.
-/

namespace CzLaw

/-- Pravne vyznamna deklarace, pro kterou build vyzaduje aspon jednu citaci. -/
initialize lawRule : Lean.TagAttribute ← Lean.registerTagAttribute `law_rule "vyzaduje citaci predpisu"

/-- Vztah citace k deklaracim, u kterych stoji. -/
inductive QuoteKind where
  /-- Opora pravidla: ustanoveni, ktere deklarace provadi nebo z nej bere hodnotu. -/
  | rule
  /-- Podminka vstupu: vymezeni, jehoz splneni model nepocita a prebira ze vstupu. -/
  | input
  /-- Mimo model: vyluka, nahrazene obecne pravidlo nebo novela ucinna az po obdobi. -/
  | excluded
  deriving Lean.ToJson, Inhabited, BEq

structure Quote where
  /-- Co citace o deklaracich doklada. -/
  kind : QuoteKind
  /-- Definice v modelu, ktere se citace tyka. -/
  ids : List Lean.Name
  /-- Predpis a zneni: `sb-<rok>-<cislo>_<datum zneni>`, napr. `sb-1992-586_2026-08-01`. -/
  source : String
  /-- ELI cesta uzlu uvnitr dokumentu, napr. `norma/cast_1/par_16/odst_1/pism_a`. -/
  path : String
  /-- Doslovny usek textu (s diakritikou). -/
  text : String
  deriving Lean.ToJson, Inhabited

/-- Zapis hodnoty ciselne deklarace pro kontrolu proti citacim. -/
class LawValue (α : Type) where
  render : α → String

instance : LawValue Int := ⟨toString⟩
instance : LawValue Nat := ⟨toString⟩
instance : LawValue Rat := ⟨fun r => s!"{r.num}/{r.den}"⟩

open Lean Meta in
/-- Vyrazy s hodnotami deklarace: konstanta sama, nebo funkce vycislena pro kazdy konstruktor
vyctoveho typu (zdanovaci obdobi). Deklarace jineho typu hodnotu nenese. -/
private def lawValueTerms (name : Name) (type : Expr) : MetaM (Option (List Expr)) := do
  let render (type value : Expr) : MetaM (Option Expr) := do
    unless ← isDefEq (← inferType type) (mkSort Level.one) do return none
    let some inst ← synthInstance? (mkApp (mkConst ``LawValue) type) | return none
    return some (mkApp3 (mkConst ``LawValue.render) type inst value)
  match type with
  | .forallE _ (.const domain _) body _ =>
    if body.hasLooseBVars then return none
    let .inductInfo ind ← getConstInfo domain | return none
    let mut terms := []
    for ctor in ind.ctors do
      let .ctorInfo c ← getConstInfo ctor | return none
      if c.numFields != 0 then return none
      let some term ← render body (mkApp (mkConst name) (mkConst ctor)) | return none
      terms := terms ++ [term]
    return some terms
  | _ => return (← render type (mkConst name)).map ([·])

open Lean Meta Elab Term in
/-- Seznam `(deklarace, hodnoty)` ciselnych deklaraci `law_rule` pod `CzLaw`. Deklarace, ktera
pouziva jinou deklaraci `law_rule`, je odvozena: hodnotu nenese a nesmi obsahovat vlastni cislo. -/
elab "law_values%" : term => do
  let env ← getEnv
  let tagged := env.constants.toList.toArray.filter fun (name, info) =>
    (`CzLaw).isPrefixOf name && lawRule.hasTag env name && info.levelParams.isEmpty
  let mut entries := []
  for (name, info) in tagged.qsort (fun a b => a.1.lt b.1) do
    let some terms ← lawValueTerms name info.type | continue
    if ((info.value?.map (·.getUsedConstants)).getD #[]).any (lawRule.hasTag env) then
      if (info.value?.bind (·.find? (·.isLit))).isSome then
        throwError "Odvozena deklarace {name} obsahuje vlastni cislo"
    else
      entries := entries ++ [← mkAppM ``Prod.mk #[toExpr name.toString, ← mkListLit (mkConst ``String) terms]]
  mkListLit (← mkAppM ``Prod #[mkConst ``String, ← mkAppM ``List #[mkConst ``String]]) entries

end CzLaw
