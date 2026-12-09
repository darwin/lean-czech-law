import CzLaw.Zdp.Dpfo.Model

/-!
# CzLaw.ZdravotniPojistne.Osvc.Model — pojistne na verejne zdravotni pojisteni OSVC za rok

Rocni pojistne osoby samostatne vydelecne cinne podle zakona c. 592/1992 Sb. Rozhodnym obdobim
je kalendarni rok (§ 4 odst. 2). Vypocet navazuje na model DPFO:

1. danovym zakladem je dilci zaklad dane § 7 zakona o danich z prijmu (§ 3a odst. 1),
2. vymerovacim zakladem je 50 % danoveho zakladu (§ 3a odst. 1),
3. pojistne se odvadi nejmene z minimalniho vymerovaciho zakladu, dvanactinasobku 50 % prumerne
   mzdy (§ 3a odst. 2),
4. minimalni vymerovaci zaklad se snizi na pomernou cast podle poctu kalendarnich mesicu, ve
   kterych pro osobu platil (§ 3a odst. 3 a 4),
5. pojistne cini 13,5 % vymerovaciho zakladu a zaokrouhluje se na cele koruny nahoru (§ 2).

Co model zamerne vynechava, je oznaceno `-- MODEL:` a shrnuto v README.
-/

namespace CzLaw.ZdravotniPojistne.Osvc

open CzLaw.Zdp.Dpfo (Params Taxpayer CashFlow partial7 cash)

/-! ## Castky ze zakona -/

/-- § 2 odst. 1: pojistne cini 13,5 % z vymerovaciho zakladu. -/
def ratePct : Rat := 13.5
/-- § 3a odst. 1: vymerovacim zakladem je 50 % danoveho zakladu. -/
def baseSharePct : Nat := 50
/-- § 3a odst. 2: minimalni vymerovaci zaklad je dvanactinasobek podilu prumerne mzdy. -/
def minimumMultiple : Nat := 12
/-- § 3a odst. 2: podil prumerne mzdy v minimalnim vymerovacim zakladu, 50 %. -/
def minimumWagePct : Nat := 50

/-! ## Minimalni vymerovaci zaklad -/

/-- § 3a odst. 2: prumerna mzda pro ucely zdravotniho pojistneho. Soucin vseobecneho vymerovaciho
zakladu a prepocitaciho koeficientu, zaokrouhleny na cele Kc nahoru. Obe hodnoty stanovi narizeni
vlady a model je prebira z parametru roku. -/
def averageWage (p : Params) : Int := (p.assessmentBase * p.conversionCoefficient).ceil

/-- § 3a odst. 2: minimalni vymerovaci zaklad za cele rozhodne obdobi. -/
def annualMinimumBase (p : Params) : Rat := minimumMultiple * percent minimumWagePct (averageWage p)

/-- § 3a odst. 4: minimalni vymerovaci zaklad snizeny na pomernou cast podle poctu kalendarnich
mesicu. `months` je pocet mesicu rozhodneho obdobi, ve kterych minimum platilo. Pro osobu, pro
kterou minimum neplati po cele rozhodne obdobi (§ 3a odst. 3), je to nula. -/
-- MODEL: pocet mesicu prebira model ze vstupu. Mesic se nezapocte, pokud po cely kalendarni mesic
-- osoba nebyla OSVC, mela narok na nemocenske, penezitou pomoc v materstvi nebo dlouhodobe
-- osetrovne z pojisteni OSVC, anebo pro ni platila vyjimka podle § 3a odst. 3.
def minimumBase (p : Params) (months : Nat) : Rat := annualMinimumBase p * (min months 12 : Nat) / 12

/-! ## Vymerovaci zaklad a pojistne -/

/-- § 3a odst. 1: vymerovacim zakladem je 50 % danoveho zakladu. -/
def assessmentBase (taxBase : Rat) : Rat := percent baseSharePct taxBase

/-- § 3a odst. 2 a 3: pojistne se odvadi z vymerovaciho zakladu, nejmene vsak z minimalniho.
Bez minima je zakladem vymerovaci zaklad podle odstavce 1. -/
-- MODEL: pri ztrate bez minima je zaklad nulovy. Zakon zaporny zaklad neupravuje, prehled OSVC
-- i vzorce VZP nahrazuji zaporny vysledek nulou.
def premiumBase (p : Params) (months : Nat) (taxBase : Rat) : Rat :=
  max (assessmentBase taxBase) (minimumBase p months)

/-- § 2: 13,5 % ze zakladu pro odvod pojistneho, zaokrouhleno na cele koruny nahoru. Argumenty
jsou pocet mesicu s minimem a danovy zaklad, tedy dilci zaklad dane § 7 ZDP. -/
def premiumFor (p : Params) (months : Nat) (taxBase : Rat) : Int :=
  (percent ratePct (premiumBase p months taxBase)).ceil

/-- § 3a odst. 1: danovym zakladem je dilci zaklad dane z prijmu ze samostatne cinnosti. -/
-- MODEL: mimo pausalni rezim (§ 3a odst. 5 az 7), stejne jako model DPFO. Dilci zaklad prebirame
-- presny vcetne zlomku koruny (doc/otazky.md, otazka 9). Pojistne ze zamestnani (§ 3) nepocitame.
-- MODEL: skutecne vydaje v dilcim zakladu neobsahuji pojistne OSVC (§ 25 odst. 1 pism. g ZDP),
-- pojistne proto dilci zaklad zpetne nemeni.
def premium (p : Params) (months : Nat) (t : Taxpayer) : Int := premiumFor p months (partial7 t)

/-! ## Vysledek -/

/-- Mezivysledky a vysledek rocniho pojistneho OSVC v poradi radku prehledu pro zdravotni pojistovnu. -/
structure Result where
  /-- § 3a odst. 1: 50 % dilciho zakladu dane § 7 ZDP. -/
  assessmentBase : Rat
  /-- § 3a odst. 2 a 4: minimalni vymerovaci zaklad za mesice, ve kterych platil. -/
  minimumBase : Rat
  /-- § 3a odst. 2: zaklad, ze ktereho se pojistne odvadi. -/
  premiumBase : Rat
  /-- § 2: pojistne za rozhodne obdobi. -/
  premium : Int
  deriving Repr

def compute (p : Params) (months : Nat) (t : Taxpayer) : Result :=
  { assessmentBase := assessmentBase (partial7 t), minimumBase := minimumBase p months,
    premiumBase := premiumBase p months (partial7 t), premium := premium p months t }

/-- Konstrukce modelu: penezni tok po rocni DPFO a po rocnim pojistnem OSVC.
-- MODEL: pojistne priradime roku, za ktery se plati. Zalohy, doplatek a preplatek (§ 7 a § 8)
nepocitame a `flow.payments` je nesmi obsahovat. -/
def cashAfterPremium (p : Params) (months : Nat) (t : Taxpayer) (flow : CashFlow) : Int :=
  cash p t flow - premium p months t

-- `Result`, `compute` a `cashAfterPremium` jen skladaji vysledky, proto bez `law_rule`.
attribute [law_rule]
  ratePct baseSharePct minimumMultiple minimumWagePct averageWage annualMinimumBase minimumBase
  assessmentBase premiumBase premiumFor premium

end CzLaw.ZdravotniPojistne.Osvc
