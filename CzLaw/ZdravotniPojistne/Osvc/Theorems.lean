import CzLaw.ZdravotniPojistne.Osvc.Model
import CzLaw.Zdp.Dpfo.Theorems

/-!
# CzLaw.ZdravotniPojistne.Osvc.Theorems — vlastnosti rocniho pojistneho OSVC

Obecne vety plati pro kazde obdobi modelu a kazdy danovy zaklad, tedy i pro ztratu. Cast o roce
2026 overuje castky proti zverejnenym udajum a proti syntetickym variantam z `examples/`.
-/

namespace CzLaw.ZdravotniPojistne.Osvc

open CzLaw.Zdp.Dpfo (Params Taxpayer SelfEmployed p2026 partial7 cash partial7_flat_le_actual_iff)

/-! ## Prumerna mzda -/

/-- § 3a odst. 2 urcuje prumernou mzdu stejnym vypoctem jako § 23b odst. 4 zakona c. 589/1992 Sb.,
na ktery odkazuje § 21g odst. 2 ZDP. Obe castky se proto v kazdem obdobi shoduji. -/
theorem averageWage_eq (p : Params) : averageWage p = p.averageWage := rfl

/-! ## Minimalni vymerovaci zaklad -/

private theorem ceil_mono {a b : Rat} (h : a ≤ b) : a.ceil ≤ b.ceil :=
  Rat.ceil_le_iff.mpr (Rat.le_trans h Rat.le_ceil)

/-- § 3a odst. 2: neni-li vymerovaci zaklad vyssi nez minimalni, odvadi se pojistne z minimalniho. -/
theorem premiumBase_of_le_minimum (p : Params) {b : Rat} (h : assessmentBase b ≤ minimumBase p) :
    premiumBase p b = minimumBase p := by
  unfold premiumBase
  grind

/-- **Pod hranici minima uz nizsi zaklad pojistne nesnizi.** Dva danove zaklady, jejichz polovina
nepresahne minimalni vymerovaci zaklad, vedou ke stejnemu pojistnemu. -/
theorem premiumFor_const_below_minimum (p : Params) {b b' : Rat}
    (h : assessmentBase b ≤ minimumBase p) (h' : assessmentBase b' ≤ minimumBase p) :
    premiumFor p b = premiumFor p b' := by
  simp only [premiumFor, premiumBase_of_le_minimum p h, premiumBase_of_le_minimum p h']

/-! ## Zavislost na danovem zakladu -/

/-- Pojistne je neklesajici v danovem zakladu. -/
theorem premiumFor_mono (p : Params) {b b' : Rat} (h : b ≤ b') : premiumFor p b ≤ premiumFor p b' := by
  apply ceil_mono
  simp only [premiumBase, assessmentBase, percent, ratePct, baseSharePct]
  grind

/-- Prirustek pojistneho neprekroci 13,5 % z poloviny prirustku danoveho zakladu, zaokrouhleno na
cele koruny nahoru. -/
theorem premiumFor_marginal (p : Params) {b b' : Rat} (h : b ≤ b') :
    premiumFor p b' - premiumFor p b ≤ (percent ratePct (assessmentBase (b' - b))).ceil := by
  have upper := @Rat.le_ceil (percent ratePct (premiumBase p b))
  have step := @Rat.le_ceil (percent ratePct (assessmentBase (b' - b)))
  have bound : premiumFor p b' ≤ premiumFor p b + (percent ratePct (assessmentBase (b' - b))).ceil := by
    apply Rat.ceil_le_iff.mpr
    rw [Rat.intCast_add]
    simp only [premiumFor, premiumBase, assessmentBase, percent, ratePct, baseSharePct] at *
    grind
  omega

/-- Zpusob vydaju, ktery da nizsi dilci zaklad § 7, neda vyssi pojistne. -/
theorem premium_flat_le_actual (p : Params) (s : SelfEmployed) (h : s.actualExpenses ≤ s.flatExpenses) :
    premium p { selfEmployed := { s with mode := .flat } } ≤
    premium p { selfEmployed := { s with mode := .actual } } :=
  premiumFor_mono p ((partial7_flat_le_actual_iff s).mpr h)

/-! ## Rok 2026 -/

/-- Minimalni vymerovaci zaklad pro rok 2026: 12 × 50 % × 48 967 Kc = 293 802 Kc. -/
theorem minimumBase2026 : minimumBase p2026 = 293802 := by decide +kernel

/-- Kontrola proti castkam zverejnenym VZP pro rok 2026: mesicni minimalni vymerovaci zaklad
24 483,50 Kc a z nej minimalni mesicni zaloha 3 306 Kc. -/
theorem published_monthly_minimum_2026 :
    percent minimumWagePct (averageWage p2026) = 24483.5 ∧
    (percent ratePct (percent minimumWagePct (averageWage p2026))).ceil = 3306 := by decide +kernel

/-- Minimalni vymerovaci zaklad se v roce 2026 uplatni prave do dilciho zakladu § 7 ve vysi
587 604 Kc. -/
theorem minimum_applies_iff_2026 (b : Rat) : premiumBase p2026 b = minimumBase p2026 ↔ b ≤ 587604 := by
  simp only [premiumBase, minimumBase2026, assessmentBase, percent, baseSharePct]
  grind

/-- **Pojistne z minima v roce 2026 cini 39 664 Kc** pro kazdy dilci zaklad § 7 do 587 604 Kc
vcetne ztraty. -/
theorem premium_at_minimum_2026 {b : Rat} (h : b ≤ 587604) : premiumFor p2026 b = 39664 := by
  have zero : premiumFor p2026 0 = 39664 := by decide +kernel
  rw [← zero]
  apply premiumFor_const_below_minimum <;>
    simp only [minimumBase2026, assessmentBase, percent, baseSharePct] <;> grind

/-- Rocni pojistne OSVC s povinnym minimem v roce 2026 neklesne pod 39 664 Kc. -/
theorem premium_lower_bound_2026 (b : Rat) : 39664 ≤ premiumFor p2026 b := by
  rcases Rat.le_total (a := b) (b := 587604) with h | h
  · exact Int.le_of_eq (premium_at_minimum_2026 h).symm
  · have := premiumFor_mono p2026 h
    rw [premium_at_minimum_2026 (Rat.le_refl)] at this
    exact this

/-- Zaokrouhleni nahoru drzi pojistne 39 664 Kc jeste do dilciho zakladu 587 614 Kc. Prvni
vyssi pojistne vychazi pri 587 615 Kc. -/
theorem premium_first_increase_2026 :
    (∀ b : Rat, b ≤ 587614 → premiumFor p2026 b = 39664) ∧ premiumFor p2026 587615 = 39665 := by
  refine ⟨fun b h => ?_, by decide +kernel⟩
  have top : premiumFor p2026 587614 = 39664 := by decide +kernel
  have upper := premiumFor_mono p2026 h
  have lower := premium_lower_bound_2026 b
  omega

/-- Kazdych dalsich 1 000 Kc dilciho zakladu § 7 zvysi pojistne nejvyse o 68 Kc (6,75 %). -/
theorem premium_per_thousand (p : Params) {b b' : Rat} (h : b ≤ b') (h' : b' ≤ b + 1000) :
    premiumFor p b' - premiumFor p b ≤ 68 := by
  have step := premiumFor_marginal p h
  have cap : (percent ratePct (assessmentBase (b' - b))).ceil ≤ 68 := by
    apply Rat.ceil_le_iff.mpr
    simp only [assessmentBase, percent, ratePct, baseSharePct]
    grind
  omega

/-! ## Synteticke varianty z `examples/varianty.json` -/

/-- Zivnost s prijmy 1 500 000 Kc a vydajovym pausalem 60 %: dilci zaklad 600 000 Kc. -/
def tradeFlat : Taxpayer := { selfEmployed := { trade := 1500000 } }

/-- Tataz zivnost se skutecnymi vydaji 1 000 000 Kc: dilci zaklad 500 000 Kc. -/
def tradeActual : Taxpayer :=
  { selfEmployed := { trade := 1500000, mode := .actual, actualExpenses := 1000000 } }

/-- **Vyssi skutecne vydaje snizi pojistne jen o 836 Kc.** S pausalem se pojistne pocita
z vymerovaciho zakladu 300 000 Kc a cini 40 500 Kc. Se skutecnymi vydaji klesne vymerovaci zaklad
na 250 000 Kc, pod minimum 293 802 Kc, a pojistne cini 39 664 Kc. -/
theorem flat_vs_actual_2026 :
    (compute p2026 tradeFlat).premiumBase = 300000 ∧ premium p2026 tradeFlat = 40500 ∧
    (compute p2026 tradeActual).assessmentBase = 250000 ∧
    (compute p2026 tradeActual).premiumBase = 293802 ∧ premium p2026 tradeActual = 39664 := by
  decide +kernel

/-- Tytez varianty s peneznim tokem 1 500 000 Kc prijmu a 1 000 000 Kc plateb. Na dani z prijmu
usetri skutecne vydaje 15 000 Kc, po zapocteni pojistneho 15 836 Kc. -/
theorem flat_vs_actual_cash_2026 :
    cash p2026 tradeActual ⟨1500000, 1000000⟩ - cash p2026 tradeFlat ⟨1500000, 1000000⟩ = 15000 ∧
    cashAfterPremium p2026 tradeFlat ⟨1500000, 1000000⟩ = 400340 ∧
    cashAfterPremium p2026 tradeActual ⟨1500000, 1000000⟩ = 416176 := by
  decide +kernel

end CzLaw.ZdravotniPojistne.Osvc
