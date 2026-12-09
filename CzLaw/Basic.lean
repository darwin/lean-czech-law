import Init.Data.Rat.Lemmas

/-!
# CzLaw.Basic — penize a zaokrouhlovani (spolecne pro vsechny predpisy)

Hrube vstupy a vysledna dan jsou v celych korunach (`Int`). Procentni vydaje
a odpocty pouzivaji presne racionalni castky v korunach (`Rat`).

Deleni `/` na `Int` zaokrouhluje pro kladneho delitele smerem k minus nekonecnu
(`Int.ediv`), coz je pro nezaporne castky, ktere zakon zaokrouhluje, "dolu".
-/

namespace CzLaw

/-- Zaokrouhli nezapornou castku na cela sta Kc dolu. -/
def roundDown100 (x : Int) : Int := x / 100 * 100

/-- Presny podil v korunach vcetne zlomku koruny. Sazba muze byt i necela (13,5 %). -/
def percent (p x : Rat) : Rat := x * p / 100

/-- Orizne zapornou hodnotu na nulu. -/
def pos (x : Int) : Int := max x 0

theorem roundDown100_le (x : Int) : roundDown100 x ≤ x := by
  unfold roundDown100; omega

theorem roundDown100_gt (x : Int) : x - 100 < roundDown100 x := by
  unfold roundDown100; omega

theorem roundDown100_mono {x y : Int} (h : x ≤ y) : roundDown100 x ≤ roundDown100 y := by
  unfold roundDown100; omega

theorem pos_mono {x y : Int} (h : x ≤ y) : pos x ≤ pos y := by
  unfold pos; omega

theorem pos_nonneg (x : Int) : 0 ≤ pos x := by
  unfold pos; omega

/-- Zaokrouhleni na cele Kc nahoru zachovava poradi castek. -/
theorem ceil_mono {a b : Rat} (h : a ≤ b) : a.ceil ≤ b.ceil :=
  Rat.ceil_le_iff.mpr (Rat.le_trans h Rat.le_ceil)

end CzLaw
