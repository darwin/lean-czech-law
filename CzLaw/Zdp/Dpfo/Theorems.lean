import CzLaw.Zdp.Dpfo.Model

/-!
# CzLaw.Zdp.Dpfo.Theorems — obecne vlastnosti modelu

Vety plati pro vsechny vstupy (∀), ne jen pro vybrane priklady; dokazuje je
rozhodovaci procedura `omega` pro linearni celociselnou aritmetiku. Vety o skocich
na konkretnich castkach jsou v `CzLaw.Zdp.Dpfo.Cliffs`.
-/

namespace CzLaw.Zdp.Dpfo

/-! ## § 16 — sazba -/

/-- Dan § 16 je neklesajici v zakladu dane. -/
theorem tax16_mono (p : Params) {b b' : Int} (h : b ≤ b') :
    tax16 p b ≤ tax16 p b' := by
  simp only [tax16, DanovyRad.Rounding.roundUpFromHalere, rateThreshold, rateThresholdMultiple, rateBasic, rateHigh, pos]
  omega

/-- § 16: prirustek dane je nejvyse 23 % prirustku zakladu zaokrouhlenych nahoru. -/
theorem tax16_marginal (p : Params) {b b' : Int} (h : b ≤ b') :
    tax16 p b' - tax16 p b ≤ (23 * (b' - b) + 99) / 100 := by
  simp only [tax16, DanovyRad.Rounding.roundUpFromHalere, rateThreshold, rateThresholdMultiple, rateBasic, rateHigh, pos]
  omega

/-- Do hranice 36nasobku prumerne mzdy je dan presne 15 % (zaokrouhleno nahoru). -/
theorem tax16_below (p : Params) {b : Int} (h : b ≤ rateThreshold p) :
    tax16 p b = (15 * b + 99) / 100 := by
  simp only [tax16, DanovyRad.Rounding.roundUpFromHalere, rateBasic, rateHigh, pos]
  omega

/-- Na zakladu zaokrouhlenem na stovky (§ 16 odst. 2) vychazi 15 % vzdy presne,
zaokrouhleni nahoru se uplatni az v 23% pasmu. -/
theorem tax16_exact_hundreds (p : Params) (n : Int) (h : 100 * n ≤ rateThreshold p) :
    tax16 p (100 * n) = 15 * n := by
  rw [tax16_below p h]; omega

/-! ## Zamestnanec bez deti -/

/-- Zamestnanec se skutecne srazenou zalohou (§ 38b), jen s prijmy ze zavisle cinnosti a danymi osobnimi udaji. -/
def employee (e : Int) (x : Personal := {}) : Taxpayer := { employment := e, personal := x, withheld := true }

/-- Scenar s vyplacenou hrubou mzdou a nulovymi dalsimi platbami. -/
def employeeCash (e : Int) (x : Personal := {}) : Int :=
  cash p2026 (employee e x) ⟨pos e, 0⟩

theorem childrenBenefit_nonneg : ∀ (cs : List Child), 0 ≤ childrenBenefit cs
  | [] => by simp [childrenBenefit]
  | c :: cs => by
    have := childrenBenefit_nonneg cs
    simp only [childrenBenefit, childAmount, childFirst, childSecond, childThird]
    split <;> split <;> (try split) <;> omega

theorem childBenefit_nonneg (x : Personal) : 0 ≤ childBenefit x :=
  childrenBenefit_nonneg x.children

@[simp] theorem empty_business_income : ({} : SelfEmployed).income = 0 := rfl
@[simp] theorem empty_business_expenses : ({} : SelfEmployed).expenses = 0 := by decide +kernel
@[simp] theorem empty_rent_expenses : ({} : Rent).expenses = 0 := by decide +kernel

@[simp] theorem employee_partial10 (e : Int) (x : Personal) :
    partial10 (employee e x) = 0 := rfl

theorem employee_taxBase (e : Int) (x : Personal) : taxBase (employee e x) = (pos e : Rat) := by
  rw [taxBase, employee_partial10]
  simp only [partial6, partial7, partial9, employee, empty_business_income, empty_business_expenses, empty_rent_expenses]
  grind

@[simp] theorem giftDeduction_zero {b : Rat} (hb : 0 ≤ b) : giftDeduction b 0 = 0 := by
  unfold giftDeduction
  split
  · simp only [giftMinPct, giftMinAmount] at *
    grind
  · rfl

@[simp] theorem employee_deductions (e : Int) (x : Personal) :
    deductions (employee e x) = 0 := by
  rw [deductions, employee_taxBase]
  have h := Rat.intCast_nonneg.mpr (pos_nonneg e)
  change min (pos e : Rat) (giftDeduction (pos e) 0 + 0 + 0) = 0
  rw [giftDeduction_zero h]
  grind

theorem employee_reducedBase (e : Int) (x : Personal) :
    reducedBase (employee e x) = roundDown100 (pos e) := by
  simp only [reducedBase, employee_taxBase, employee_deductions]
  rw [show (pos e : Rat) - 0 = (pos e : Rat) by grind, Rat.floor_intCast]

/-- Rocni dan po slevach u zamestnance bez deti (zjednodusena forma pro dalsi vety). -/
theorem employee_net (e : Int) (x : Personal) (hx : x.children = []) :
    (compute p2026 (employee e x)).annualNet =
      pos (tax16 p2026 (roundDown100 (pos e)) - credits35ba x) := by
  have hb : childBenefit (employee e x).personal = 0 := by
    simp [employee, childBenefit, hx, childrenBenefit]
  simp only [compute, hb, employee_reducedBase]
  have hp : (employee e x).personal = x := rfl
  rw [hp]
  simp only [show (employee e x).withheld = true from rfl, assessedTax, ite_true]
  split <;> simp only [pos, bonusMin] at * <;> omega

/-- Penize zamestnance bez deti: hruby prijem minus saldo. -/
theorem employee_cash (e : Int) (x : Personal) (hx : x.children = []) :
    employeeCash e x = pos e - pos (tax16 p2026 (roundDown100 (pos e)) - credits35ba x) := by
  simp only [employeeCash, cash, CashFlow.afterTax, employee_net e x hx, Int.sub_zero]

/-- **Vydelat vic se zamestnanci bez deti vyplati vzdy, az na zaokrouhleni.**
Kazda koruna hrubeho prijmu navic zvysi cisty prijem, s jedinou vyjimkou: kdyz
prijem prekroci celou stovku, zaokrouhleni zakladu (§ 16 odst. 2) muze stat
nejvys 22 Kc. Plati pro jakekoli slevy § 35ba. -/
theorem employee_more_pays (x : Personal) (hx : x.children = []) {e e' : Int}
    (h0 : 0 ≤ e) (h : e ≤ e') :
    employeeCash e x - 22 ≤ employeeCash e' x := by
  rcases (show e = e' ∨ e < e' by omega) with rfl | hlt
  · omega
  have he : pos e = e := by simp only [pos]; omega
  have he' : pos e' = e' := by simp only [pos]; omega
  rw [employee_cash e x hx, employee_cash e' x hx, he, he']
  have m := tax16_marginal p2026 (roundDown100_mono h)
  have r1 := roundDown100_gt e
  have r2 := roundDown100_le e'
  have r3 := roundDown100_mono h
  generalize tax16 p2026 (roundDown100 e) = a at *
  generalize tax16 p2026 (roundDown100 e') = a' at *
  generalize roundDown100 e = b at *
  generalize roundDown100 e' = b' at *
  simp only [pos]
  omega

/-- Uvnitr jedne stovky zustava dan stejna a cely prirustek mzdy zvysuje tok. -/
theorem employee_cash_same_hundred (x : Personal) (hx : x.children = []) {e e' : Int}
    (h0 : 0 ≤ e) (h : e ≤ e') (hb : roundDown100 e = roundDown100 e') :
    employeeCash e' x - employeeCash e x = e' - e := by
  rw [employee_cash e x hx, employee_cash e' x hx]
  have equal : roundDown100 (pos e) = roundDown100 (pos e') := by
    simpa [pos, Int.max_eq_left h0, Int.max_eq_left (Int.le_trans h0 h)] using hb
  rw [equal]
  unfold pos
  omega

/-- Na celych stovkach je cisty prijem zamestnance bez deti neklesajici. -/
theorem employee_more_pays_hundreds (x : Personal) (hx : x.children = []) {n n' : Int}
    (h0 : 0 ≤ n) (h : n ≤ n') :
    employeeCash (100 * n) x ≤ employeeCash (100 * n') x := by
  rcases (show n = n' ∨ n < n' by omega) with rfl | hlt
  · exact Int.le_refl _
  have he : pos (100 * n) = 100 * n := by simp only [pos]; omega
  have he' : pos (100 * n') = 100 * n' := by simp only [pos]; omega
  have r : roundDown100 (100 * n) = 100 * n := by simp only [roundDown100]; omega
  have r' : roundDown100 (100 * n') = 100 * n' := by simp only [roundDown100]; omega
  rw [employee_cash _ x hx, employee_cash _ x hx, he, he', r, r']
  have m := tax16_marginal p2026 (b := 100 * n) (b' := 100 * n') (by omega)
  have mono := tax16_mono p2026 (b := 100 * n) (b' := 100 * n') (by omega)
  generalize tax16 p2026 (100 * n) = a at *
  generalize tax16 p2026 (100 * n') = a' at *
  simp only [pos]
  omega

/-- Zamestnanec bez deti a dalsich slev neplati dan do rocniho prijmu 205 699 Kc
(15 % z 205 600 Kc je presne zakladni sleva 30 840 Kc). -/
theorem employee_zero_tax {e : Int} (h0 : 0 ≤ e) (h : e < 205700) :
    (compute p2026 (employee e)).annualNet = 0 := by
  rw [employee_net e {} rfl]
  have he : pos e = e := by simp only [pos]; omega
  rw [he]
  simp only [tax16, DanovyRad.Rounding.roundUpFromHalere, rateThreshold, rateThresholdMultiple, rateBasic, rateHigh, Params.averageWage,
    credits35ba, spouseCredit, creditTaxpayer, creditSpouse, spouseIncomeLimit, pos,
    roundDown100]
  simp
  omega

/-- ... a od 205 700 Kc uz dan plati. -/
theorem employee_pays_from : (compute p2026 (employee 205700)).annualNet = 15 := by decide +kernel

/-! ## Obecne invarianty -/

/-- Dan poplatnika neni nikdy zaporna a bonus nikdy neprekroci zvyhodneni. -/
theorem result_bounds (p : Params) (t : Taxpayer) :
    0 ≤ (compute p t).taxDue ∧ 0 ≤ (compute p t).annualBonus ∧
    (compute p t).annualBonus ≤ (compute p t).childBenefit := by
  have := childBenefit_nonneg t.personal
  simp only [compute]
  refine ⟨?_, ?_, ?_⟩ <;> (try unfold assessedTax) <;> repeat' split
  all_goals simp only [pos, bonusMin] at * <;> omega

/-! ## § 7 — pausalni vydaje -/

/-- Zivnostnik (60 %) nad 2 000 000 Kc prijmu: strop 1 200 000 Kc je vycerpan
a kazda dalsi koruna prijmu jde cela do dilciho zakladu dane. -/
theorem trade_cap (x : Int) (h : 2000000 ≤ x) :
    partial7 { selfEmployed := { trade := x } } = (x : Rat) - 1200000 := by
  simp only [partial7, SelfEmployed.income, SelfEmployed.expenses, SelfEmployed.flatExpenses,
    percent, flatCraftPct, flatTradePct, flatBizRentPct, flatOtherPct, flatCraftCap,
    flatTradeCap, flatBizRentCap, flatOtherCap]
  have hx : (2000000 : Rat) ≤ (x : Rat) := Rat.intCast_le_intCast.mpr h
  grind

/-- § 7 odst. 3 a 7: porovnani dilcich zakladu tehoz podnikatele v obou rezimech. -/
theorem partial7_flat_le_actual_iff (s : SelfEmployed) :
    partial7 { selfEmployed := { s with mode := .flat } } ≤
    partial7 { selfEmployed := { s with mode := .actual } } ↔ s.actualExpenses ≤ s.flatExpenses := by
  change (s.income : Rat) - s.flatExpenses ≤ s.income - s.actualExpenses ↔ _
  grind

/-! ## § 10 a § 4 — osvobozeni "do limitu" je vse, nebo nic -/

/-- Kdyz uhrn prijmu prekroci limit, zdani se cely zisk, ne jen cast nad limitem. -/
theorem exempt_all_or_nothing (limit proceeds cost : Int) (h : limit < proceeds) :
    exemptUpTo limit proceeds cost = pos (proceeds - cost) := by
  simp only [exemptUpTo]; split <;> omega

end CzLaw.Zdp.Dpfo
