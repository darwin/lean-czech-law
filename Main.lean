import Lean.Data.Json
import CzLaw

/-!
# dpfo — vypocet variant dane z prijmu fyzickych osob ze souboru JSON

Pouziti: `lake exe dpfo <soubor.json>`

Soubor nese seznam variant; kazda varianta je jeden poplatnik za rok 2026. Vystup je
tabulka radku vypoctu (sloupec = varianta). Chybejici klic znamena nulu nebo `false`.
Format popisuje README, priklad je `examples/varianty.json`.

Soubor se skutecnymi castkami patri mimo repozitar (viz AGENTS.md).
-/

open Lean CzLaw.Zdp.Dpfo

def num (j : Json) (k : String) : Except String Int :=
  match j.getObjValD k with
  | .null => pure 0
  | v => match v.getInt? with
    | .ok i => pure i
    | .error _ => throw s!"klic '{k}' musi byt cele cislo (Kc)"

def flag (j : Json) (k : String) : Except String Bool :=
  match j.getObjValD k with
  | .null => pure false
  | v => match v.getBool? with
    | .ok b => pure b
    | .error _ => throw s!"klic '{k}' musi byt true/false"

def expMode (j : Json) (k : String) : Except String ExpenseMode :=
  match j.getObjValD k with
  | .null => pure .flat
  | v => match v.getStr? with
    | .ok "pausal" => pure .flat
    | .ok "skutecne" => pure .actual
    | _ => throw s!"klic '{k}' musi byt \"pausal\" nebo \"skutecne\""

def parseTaxpayer (j : Json) : Except String Taxpayer := do
  let o := j.getObjValD "osvc"
  let rj := j.getObjValD "najem"
  let x := j.getObjValD "ostatni"
  let d := j.getObjValD "odpocty"
  let p := j.getObjValD "osobni"
  let inv ← match p.getObjValD "invalidita" with
    | .null => pure Invalidity.none
    | v => match v.getStr? with
      | .ok "zadna" => pure .none
      | .ok "1-2" => pure .firstOrSecond
      | .ok "3" => pure .third
      | _ => throw "osobni.invalidita musi byt \"zadna\", \"1-2\" nebo \"3\""
  let children ← match p.getObjValD "deti" with
    | .null => pure []
    | v => match v.getArr? with
      | .ok a => (a.toList.zip (List.range a.size)).mapM fun (k, i) => match k with
        | .bool b => pure ({ order := i + 1, ztpp := b } : Child)
        | o => do
          let n ← num o "poradi"
          if n < 1 then throw "osobni.deti[].poradi je poradi v domacnosti od 1"
          pure { order := n.toNat, ztpp := ← flag o "ztpp" }
      | .error _ => throw "osobni.deti je seznam: true/false (ZTP/P) nebo {\"poradi\": n, \"ztpp\": b}"
  pure {
    employment := (← num j "zamestnani")
    selfEmployed := {
      craft := (← num o "remeslo")
      trade := (← num o "zivnost")
      bizRent := (← num o "najemObchodni")
      other := (← num o "jine")
      mode := (← expMode o "vydaje")
      actualExpenses := (← num o "skutecneVydaje") }
    rent := {
      income := (← num rj "prijmy")
      mode := (← expMode rj "vydaje")
      actualExpenses := (← num rj "skutecneVydaje") }
    other := {
      securitiesProceeds := (← num x "cpPrijmy")
      securitiesCost := (← num x "cpNaklady")
      cryptoProceeds := (← num x "kryptoPrijmy")
      cryptoCost := (← num x "kryptoNaklady")
      occasional := (← num x "prilezitostne")
      occasionalCost := (← num x "prilezitostneNaklady") }
    deductions := {
      gifts := (← num d "dary")
      mortgageInterest := (← num d "uroky")
      mortgageMonths := (← match d.getObjValD "urokyMesicu" with
        | .null => pure 12
        | v => match v.getNat? with
          | .ok m => pure m
          | .error _ => throw "odpocty.urokyMesicu je pocet mesicu 0 az 12")
      retirement := (← num d "sporeni") }
    personal := {
      spouseWithToddler := (← flag p "manzelSDitetemDo3")
      spouseIncome := (← num p "prijemManzela")
      spouseZtpp := (← flag p "manzelZtpp")
      invalidity := inv
      ztpp := (← flag p "ztpp")
      children := children } }

/-- Castka s mezerami po tisicich. -/
def fmt (i : Int) : String :=
  let s := toString i.natAbs
  let rec go (cs : List Char) : List Char :=
    if cs.length ≤ 3 then cs else go (cs.take (cs.length - 3)) ++ [' '] ++ cs.drop (cs.length - 3)
  (if i < 0 then "-" else "") ++ String.ofList (go s.toList)

def padL (n : Nat) (s : String) : String := String.ofList (List.replicate (n - s.length) ' ') ++ s
def padR (n : Nat) (s : String) : String := s ++ String.ofList (List.replicate (n - s.length) ' ')

def rows : List (String × (Params → Taxpayer → Int)) := [
  ("dilci zaklad § 6", fun _ t => partial6 t),
  ("dilci zaklad § 7", fun _ t => partial7 t),
  ("dilci zaklad § 9", fun _ t => partial9 t),
  ("dilci zaklad § 10", fun _ t => partial10 t),
  ("zaklad dane § 5", fun _ t => taxBase t),
  ("nezdanitelne casti § 15", fun _ t => deductions t),
  ("zaklad zaokr. § 16/2", fun _ t => reducedBase t),
  ("dan § 16", fun p t => (compute p t).tax16),
  ("slevy § 35ba", fun p t => (compute p t).credits35ba),
  ("dan po slevach", fun p t => (compute p t).taxAfterCredits),
  ("zvyhodneni § 35c", fun p t => (compute p t).childBenefit),
  ("  z toho sleva", fun p t => (compute p t).childCredit),
  ("  z toho bonus", fun p t => (compute p t).bonus),
  ("DAN POPLATNIKA", fun p t => (compute p t).taxDue),
  ("SALDO (dan - bonus)", fun p t => (compute p t).net),
  ("ZUSTANE PO NAKLADECH A DANI", fun p t => cash p t)]

def table (vs : List (String × Taxpayer)) : String := Id.run do
  let w := 14
  let mut out := padR 30 "" ++ String.join (vs.map fun (n, _) => padL w (n.take (w - 1)).toString) ++ "\n"
  for (label, f) in rows do
    out := out ++ padR 30 label ++ String.join (vs.map fun (_, t) => padL w (fmt (f p2026 t))) ++ "\n"
  return out

def main (args : List String) : IO UInt32 := do
  match args with
  | [path] =>
    let txt ← IO.FS.readFile path
    match (Json.parse txt >>= fun j => do
        let vs ← (j.getObjValD "varianty").getArr?
        vs.toList.mapM fun v => do
          let n := match v.getObjValD "nazev" with | .str s => s | _ => "?"
          pure (n, ← parseTaxpayer v)) with
    | .ok vs =>
      IO.println s!"Dan z prijmu fyzickych osob za rok {p2026.year} (zakon c. 586/1992 Sb., zneni od 1. 8. 2026)"
      IO.println ""
      IO.print (table vs)
      return 0
    | .error e =>
      IO.eprintln s!"chyba: {e}"
      return 1
  | _ =>
    IO.eprintln "pouziti: lake exe dpfo <soubor.json>"
    return 2
