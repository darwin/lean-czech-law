import CzLaw.Quote

/-!
# CzLaw.DanovyRad.Rounding — zakon c. 280/2009 Sb., danovy rad

Zatim jen zaokrouhleni dane (§ 146), ktere pouzivaji modely jednotlivych dani.
-/

namespace CzLaw.DanovyRad.Rounding

/-- § 146 odst. 1: dan se zaokrouhluje na cele koruny nahoru. Vstup je castka v halerich
(§ 146 odst. 3: vypocet ze sazby s presnosti na dve desetinna mista, bez postupneho
zaokrouhlovani), vystup v celych korunach. -/
def roundUpFromHalere (h : Int) : Int := (h + 99) / 100

theorem roundUpFromHalere_spec (h : Int) :
    100 * roundUpFromHalere h - 100 < h ∧ h ≤ 100 * roundUpFromHalere h := by
  unfold roundUpFromHalere; omega

attribute [law_rule] roundUpFromHalere

end CzLaw.DanovyRad.Rounding
