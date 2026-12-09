/-!
# CzLaw.Basic — penize a zaokrouhlovani (spolecne pro vsechny predpisy)

Castky jsou v celych korunach a maji primo typ `Int` (alias by je pred taktikou
`omega` schoval). Zakon uvadi sazby v procentech a zaokrouhleni "na cela sta Kc
dolu" nebo "na cele koruny nahoru"; oboji je tu celociselna operace, takze kazdy
vypocet je presny a rozhodnutelny.

Deleni `/` na `Int` zaokrouhluje pro kladneho delitele smerem k minus nekonecnu
(`Int.ediv`), coz je pro nezaporne castky, ktere zakon zaokrouhluje, "dolu".
-/

namespace CzLaw

/-- Zaokrouhli nezapornou castku na cela sta Kc dolu. -/
def roundDown100 (x : Int) : Int := x / 100 * 100

/-- `p` procent z `x`, zaokrouhleno na cele Kc dolu. -/
def pctDown (p : Nat) (x : Int) : Int := x * p / 100

/-- `p` procent z `x`, zaokrouhleno na cele Kc nahoru (pro `x ≥ 0`). -/
def pctUp (p : Nat) (x : Int) : Int := (x * p + 99) / 100

/-- Orizne zapornou hodnotu na nulu. -/
def pos (x : Int) : Int := max x 0

theorem roundDown100_le (x : Int) (_h : 0 ≤ x) : roundDown100 x ≤ x := by
  unfold roundDown100; omega

theorem roundDown100_gt (x : Int) : x - 100 < roundDown100 x := by
  unfold roundDown100; omega

theorem roundDown100_mono {x y : Int} (h : x ≤ y) : roundDown100 x ≤ roundDown100 y := by
  unfold roundDown100; omega

theorem pos_mono {x y : Int} (h : x ≤ y) : pos x ≤ pos y := by
  unfold pos; omega

theorem pos_nonneg (x : Int) : 0 ≤ pos x := by
  unfold pos; omega

end CzLaw
