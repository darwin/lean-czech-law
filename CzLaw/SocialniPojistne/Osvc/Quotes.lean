import CzLaw.SocialniPojistne.Osvc.Model
import CzLaw.Quote

/-!
# CzLaw.SocialniPojistne.Osvc.Quotes — doslovne citace ustanoveni

Citace zakona c. 589/1992 Sb. a zakona c. 155/1995 Sb. ve znenich ucinnych od 1. 11. 2026. Behem
roku 2026 byla ucinna tri zneni prvniho (od 1. 1., 1. 7. a 1. 11.) a dve zneni druheho (od 1. 1.
a 1. 11.) a `tools/check_quotes.py` hlida, ze citovane uzly maji ve vsech stejny text.

Vyjimkou je § 14 odst. 5 zakona c. 589/1992 Sb., ktery od 1. 7. 2026 zmenil zakon c. 90/2026 Sb.
Citujeme obe jeho podoby a prechodne ustanoveni, podle ktereho se rocni pojistne za rok 2026 pocita
z nizsiho zakladu. Druhy citaci popisuje `CzLaw.Quote`.
-/

namespace CzLaw.SocialniPojistne.Osvc

def quotes : List Quote := [
  -- Zakon c. 589/1992 Sb.: kdo pojistne plati a z ceho.
  ⟨.rule, [``premiumBase], "sb-1992-589_2026-11-01", "norma/par_3/odst_4",
    "Osoby samostatně výdělečně činné jsou povinny platit pojistné na důchodové pojištění a příspěvek na státní politiku zaměstnanosti, pokud jsou účastny důchodového pojištění podle předpisů o důchodovém pojištění"⟩,
  ⟨.input, [``Activity], "sb-1992-589_2026-11-01", "norma/par_3/odst_4",
    "kdy se samostatná výdělečná činnost považuje za hlavní samostatnou výdělečnou činnost a za vedlejší samostatnou výdělečnou činnost, stanoví zákon o důchodovém pojištění"⟩,
  ⟨.excluded, [``premiumFor], "sb-1992-589_2026-11-01", "norma/par_3/odst_4",
    "osoby samostatně výdělečně činné jsou povinny platit pojistné na nemocenské pojištění, pokud jsou účastny nemocenského pojištění podle předpisů o nemocenském pojištění"⟩,
  ⟨.rule, [``premiumFor], "sb-1992-589_2026-11-01", "norma/par_4/frag_2460467",
    "Výše pojistného se stanoví procentní sazbou z vyměřovacího základu zjištěného za rozhodné období."⟩,
  ⟨.rule, [``premiumFor, ``premium], "sb-1992-589_2026-11-01", "norma/par_6/odst_2",
    "U osoby samostatně výdělečně činné je rozhodným obdobím, z něhož se zjišťuje vyměřovací základ pro pojistné na důchodové pojištění a příspěvek na státní politiku zaměstnanosti, kalendářní rok, za který se toto pojistné a příspěvek platí."⟩,
  ⟨.rule, [``ratePct, ``premiumFor], "sb-1992-589_2026-11-01", "norma/par_7/odst_1/pism_e/bod_1",
    "29,2 % z vyměřovacího základu stanoveného podle § 5b odst. 1 až 3, z toho 28 % na důchodové pojištění a 1,2 % na státní politiku zaměstnanosti, jde-li o osobu samostatně výdělečně činnou účastnou důchodového pojištění"⟩,
  ⟨.rule, [``premiumFor], "sb-1992-589_2026-11-01", "norma/par_7/odst_3",
    "Pojistné se zaokrouhluje na celé koruny směrem nahoru."⟩,
  ⟨.excluded, [``premiumFor], "sb-1992-589_2026-11-01", "norma/par_14bb/odst_1",
    "má nárok na slevu na pojistném na důchodové pojištění a příspěvku na státní politiku zaměstnanosti za kalendářní rok ve výši 6,5 % z vyměřovacího základu stanoveného podle § 5b odst. 1 až 3"⟩,
  -- Vymerovaci zaklad a jeho minimum.
  ⟨.rule, [``baseSharePct, ``assessmentBase], "sb-1992-589_2026-11-01", "norma/par_5b/odst_1",
    "je částka určená touto osobou, která činí nejméně 50 % daňového základu před rokem 2024 a od roku 2024 55 % daňového základu"⟩,
  ⟨.rule, [``premium], "sb-1992-589_2026-11-01", "norma/par_5b/odst_1",
    "daňovým základem se pro účely tohoto zákona rozumí dílčí základ daně z příjmů ze samostatné činnosti podle zákona o daních z příjmů"⟩,
  ⟨.excluded, [``premium], "sb-1992-589_2026-11-01", "norma/par_5b/odst_1",
    "nebo by byly, pokud by podléhaly zdanění v České republice"⟩,
  ⟨.excluded, [``premiumBase], "sb-1992-589_2026-11-01", "norma/par_5b/odst_1",
    "Vykonávala-li osoba samostatně výdělečně činná v kalendářním roce hlavní samostatnou výdělečnou činnost i vedlejší samostatnou výdělečnou činnost a za dobu, po kterou vykonávala vedlejší samostatnou výdělečnou činnost, není účastna důchodového pojištění, považuje se za daňový základ poměrná část daňového základu"⟩,
  ⟨.rule, [``premiumBase], "sb-1992-589_2026-11-01", "norma/par_5b/odst_2",
    "Vyměřovací základ osoby samostatně výdělečně činné pro pojistné na důchodové pojištění a příspěvek na státní politiku zaměstnanosti činí nejméně, vykonávala-li osoba samostatně výdělečně činná v kalendářním roce"⟩,
  ⟨.rule, [``minimumBase], "sb-1992-589_2026-11-01", "norma/par_5b/odst_2/pism_a",
    "jen hlavní samostatnou výdělečnou činnost, součin nejnižšího měsíčního vyměřovacího základu stanoveného podle § 14 odst. 5 věty první nebo druhé a platného pro kalendářní rok, za který se stanoví vyměřovací základ, a počtu kalendářních měsíců tohoto kalendářního roku, v nichž byla hlavní samostatná výdělečná činnost vykonávána aspoň po část kalendářního měsíce"⟩,
  ⟨.input, [``minimumBase], "sb-1992-589_2026-11-01", "norma/par_5b/odst_2/pism_a",
    "Do tohoto počtu kalendářních měsíců se nezahrnují kalendářní měsíce, v nichž po celý kalendářní měsíc osoba samostatně výdělečně činná vykonávající hlavní samostatnou výdělečnou činnost měla nárok na výplatu nemocenského, peněžité pomoci v mateřství nebo dlouhodobého ošetřovného z nemocenského pojištění osob samostatně výdělečně činných"⟩,
  ⟨.rule, [``minimumBase], "sb-1992-589_2026-11-01", "norma/par_5b/odst_2/pism_b",
    "jen vedlejší samostatnou výdělečnou činnost a za dobu výkonu této činnosti je účastna důchodového pojištění, součin nejnižšího měsíčního vyměřovacího základu stanoveného podle § 14 odst. 5 věty třetí a platného pro kalendářní rok, za který se stanoví vyměřovací základ, a počtu kalendářních měsíců tohoto kalendářního roku, v nichž byla vedlejší samostatná výdělečná činnost vykonávána aspoň po část kalendářního měsíce"⟩,
  ⟨.input, [``minimumBase], "sb-1992-589_2026-11-01", "norma/par_5b/odst_2/pism_b",
    "Do tohoto počtu kalendářních měsíců se nezahrnují kalendářní měsíce, v nichž po celý kalendářní měsíc osoba samostatně výdělečně činná vykonávající vedlejší samostatnou výdělečnou činnost měla nárok na výplatu nemocenského, peněžité pomoci v mateřství nebo dlouhodobého ošetřovného z nemocenského pojištění osob samostatně výdělečně činných"⟩,
  ⟨.input, [``minimumBase], "sb-1992-589_2026-11-01", "norma/par_5b/odst_2/pism_b",
    "U poživatele starobního důchodu nebo invalidního důchodu pro invaliditu třetího stupně se pro účely tohoto zákona dobou, po kterou tento poživatel měl nárok na výplatu nemocenského z nemocenského pojištění osob samostatně výdělečně činných, rozumí též doba dočasné pracovní neschopnosti po uplynutí podpůrčí doby"⟩,
  ⟨.excluded, [``minimumBase], "sb-1992-589_2026-11-01", "norma/par_5b/odst_2/pism_c",
    "hlavní samostatnou výdělečnou činnost i vedlejší samostatnou výdělečnou činnost a za dobu výkonu vedlejší samostatné výdělečné činnosti je účastna důchodového pojištění, součet dílčího vyměřovacího základu z hlavní samostatné výdělečné činnosti a dílčího vyměřovacího základu z vedlejší samostatné výdělečné činnosti"⟩,
  ⟨.excluded, [``premium], "sb-1992-589_2026-11-01", "norma/par_5b/odst_3",
    "Vyměřovací základ osoby samostatně výdělečně činné, jejíž daň z příjmů je rovna paušální dani, činí součin měsíčního vyměřovacího základu pro pásmo paušálního režimu"⟩,
  -- Nejnizsi mesicni vymerovaci zaklad: podoba od 1. 7. 2026, nahrazena podoba a prechodne ustanoveni.
  ⟨.rule, [``mainMinimumPct, ``monthlyMinimumBase], "sb-1992-589_2026-11-01", "norma/par_14/odst_5",
    "Měsíční vyměřovací základ osoby samostatně výdělečně činné vykonávající hlavní samostatnou výdělečnou činnost činí nejméně 35 % průměrné mzdy."⟩,
  ⟨.excluded, [``monthlyMinimumBase], "sb-1992-589_2026-11-01", "norma/par_14/odst_5",
    "v bezprostředně následujících 2 kalendářních letech činí měsíční vyměřovací základ této osoby samostatně výdělečně činné nejméně 25 % průměrné mzdy"⟩,
  ⟨.rule, [``secondaryMinimumPct, ``monthlyMinimumBase], "sb-1992-589_2026-11-01", "norma/par_14/odst_5",
    "Měsíční vyměřovací základ osoby samostatně výdělečně činné, která se pro účely placení záloh považuje za osobu vykonávající vedlejší samostatnou výdělečnou činnost (§ 13a odst. 7 a 8), činí nejméně 11 % průměrné mzdy."⟩,
  ⟨.excluded, [``monthlyMinimumBase], "sb-1992-589_2026-01-01", "norma/par_14/odst_5",
    "činí nejméně 30 % průměrné mzdy v roce 2024, 35 % průměrné mzdy v roce 2025 a 40 % průměrné mzdy od roku 2026"⟩,
  ⟨.rule, [``secondaryMinimumPct, ``monthlyMinimumBase], "sb-1992-589_2026-01-01", "norma/par_14/odst_5",
    "Měsíční vyměřovací základ osoby samostatně výdělečně činné, která se pro účely placení záloh považuje za osobu vykonávající vedlejší samostatnou výdělečnou činnost (§ 13a odst. 7 a 8), činí nejméně 11 % průměrné mzdy."⟩,
  ⟨.rule, [``monthlyMinimumBase, ``minimumBase], "sb-2026-90_2026-07-01", "novela/cl_2/bod_5",
    "za rok 2026 podle § 5b odst. 2 písm. a) nebo c) anebo odst. 3 zákona č. 589/1992 Sb., ve znění účinném ode dne nabytí účinnosti tohoto zákona, se za nejnižší měsíční vyměřovací základ považuje základ podle § 14 odst. 5 věty první nebo druhé zákona č. 589/1992 Sb., ve znění účinném ode dne nabytí účinnosti tohoto zákona"⟩,
  ⟨.rule, [``monthlyMinimumBase], "sb-1992-589_2026-11-01", "norma/par_14/odst_13",
    "Měsíční vyměřovací základ se zaokrouhluje na celé koruny směrem nahoru."⟩,
  -- Maximalni vymerovaci zaklad.
  ⟨.rule, [``maximumMultiple, ``maximumBase, ``premiumBase], "sb-1992-589_2026-11-01", "norma/par_15a/odst_5",
    "Maximálním vyměřovacím základem osoby samostatně výdělečně činné pro pojistné na důchodové pojištění a příspěvek na státní politiku zaměstnanosti je částka ve výši čtyřicetiosminásobku průměrné mzdy."⟩,
  ⟨.excluded, [``premiumBase], "sb-1992-589_2026-11-01", "norma/par_15a/odst_6",
    "Byla-li osoba samostatně výdělečně činná v kalendářním roce též zaměstnancem a součet vyměřovacího základu nebo úhrnu vyměřovacích základů zaměstnance a vyměřovacího základu osoby samostatně výdělečně činné pro pojistné na důchodové pojištění a příspěvek na státní politiku zaměstnanosti přesáhl maximální vyměřovací základ osoby samostatně výdělečně činné stanovený podle odstavce 5"⟩,
  -- Zalohy a doplatek model nerozlisuje, pojistne neni danovym vydajem.
  ⟨.excluded, [``premium], "sb-1992-589_2026-11-01", "norma/par_14/odst_1",
    "Zálohy na pojistné se platí na jednotlivé celé kalendářní měsíce."⟩,
  ⟨.excluded, [``premium], "sb-1992-589_2026-11-01", "norma/par_14/odst_12",
    "Doplatek na pojistném se stanoví ve výši rozdílu mezi výší pojistného na důchodové pojištění a příspěvku na státní politiku zaměstnanosti stanoveného podle § 4 a výší záloh na pojistné zaplacených za rozhodné období."⟩,
  ⟨.input, [``premium], "sb-1992-586_2026-08-01", "norma/cast_3/par_25/odst_1/pism_g",
    "pojistné na sociální zabezpečení a příspěvek na státní politiku zaměstnanosti a pojistné na veřejné zdravotní pojištění hrazené veřejnou obchodní společností za společníky této obchodní společnosti, komanditní společností za komplementáře, poplatníkem majícím příjmy ze samostatné činnosti"⟩,
  -- Zakon c. 155/1995 Sb.: druh cinnosti.
  ⟨.input, [``Activity], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_9/odst_6",
    "Samostatná výdělečná činnost se považuje za vedlejší samostatnou výdělečnou činnost, pokud osoba samostatně výdělečně činná v kalendářním roce"⟩,
  ⟨.input, [``Activity], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_9/odst_6/pism_a",
    "vykonávala zaměstnání"⟩,
  ⟨.input, [``Activity], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_9/odst_6/pism_b",
    "měla nárok na výplatu invalidního důchodu nebo jí byl přiznán starobní důchod"⟩,
  ⟨.input, [``Activity], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_9/odst_6/pism_c",
    "měla nárok na peněžitou pomoc v mateřství nebo nemocenské z důvodu těhotenství a porodu, pokud tyto dávky náleží z nemocenského pojištění zaměstnanců"⟩,
  ⟨.input, [``Activity], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_9/odst_6/pism_d",
    "osobně pečovala o dítě do 4 let věku"⟩,
  ⟨.input, [``Activity], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_9/odst_6/pism_e",
    "osobně pečovala o osobu mladší 10 let, která je závislá na pomoci jiné osoby ve stupni I (lehká závislost), nebo o osobu, která je závislá na pomoci jiné osoby ve stupni II (středně těžká závislost) nebo stupni III (těžká závislost) anebo stupni IV (úplná závislost)"⟩,
  ⟨.input, [``Activity], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_9/odst_6/pism_f",
    "byla nezaopatřeným dítětem podle § 20 odst. 4 písm. a)"⟩,
  ⟨.input, [``Activity], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_9/odst_7",
    "Samostatná výdělečná činnost se považuje za vedlejší samostatnou výdělečnou činnost v těch kalendářních měsících, v nichž aspoň po část měsíce byla vykonávána samostatná výdělečná činnost, a v této době výkonu samostatné výdělečné činnosti aspoň po část této doby trvaly skutečnosti uvedené v odstavci 6."⟩,
  ⟨.input, [``Activity], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_9/odst_9",
    "Samostatná výdělečná činnost se považuje za hlavní samostatnou výdělečnou činnost v období, ve kterém se podle odstavců 6 až 8 samostatná výdělečná činnost nepovažuje za vedlejší samostatnou výdělečnou činnost."⟩,
  -- Zakon c. 155/1995 Sb.: ucast na pojisteni a rozhodna castka.
  ⟨.rule, [``participates], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_1",
    "Osoba samostatně výdělečně činná je v kalendářním roce účastna pojištění po dobu, po kterou vykonávala hlavní samostatnou výdělečnou činnost."⟩,
  ⟨.rule, [``participates], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_2",
    "Osoba samostatně výdělečně činná je v kalendářním roce účastna pojištění po dobu, po kterou vykonávala vedlejší samostatnou výdělečnou činnost, pokud její příjem z vedlejší samostatné výdělečné činnosti dosáhl v kalendářním roce aspoň rozhodné částky"⟩,
  ⟨.rule, [``decisiveMultiple, ``annualDecisiveAmount], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_2",
    "rozhodná částka činí 2,4násobek částky, která se stanoví jako součin všeobecného vyměřovacího základu (§ 17 odst. 2) za kalendářní rok, který o dva roky předchází kalendářnímu roku, za který se posuzuje účast na pojištění, a přepočítacího koeficientu (§ 17 odst. 4) pro úpravu tohoto všeobecného vyměřovacího základu"⟩,
  ⟨.excluded, [``participates], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_2",
    "Byla-li v kalendářním roce vykonávána hlavní samostatná výdělečná činnost i vedlejší samostatná výdělečná činnost, stanoví se příjem z vedlejší samostatné výdělečné činnosti tak"⟩,
  ⟨.rule, [``participates], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_2",
    "Za příjem ze samostatné výdělečné činnosti se pro účely tohoto zákona považuje daňový základ osoby samostatně výdělečně činné určený podle zákona o pojistném na sociální zabezpečení a příspěvku na státní politiku zaměstnanosti"⟩,
  ⟨.rule, [``annualDecisiveAmount], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_2",
    "Rozhodná částka se zaokrouhluje na celé koruny směrem nahoru."⟩,
  ⟨.rule, [``decisiveParts, ``decisiveAmount], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_3",
    "Rozhodná částka se sníží o jednu dvanáctinu za každý kalendářní měsíc, v němž po celý měsíc nebyla vykonávána vedlejší samostatná výdělečná činnost"⟩,
  ⟨.input, [``decisiveAmount], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_3",
    "a za každý kalendářní měsíc, v němž po celý měsíc osoba samostatně výdělečně činná vykonávající vedlejší samostatnou výdělečnou činnost měla nárok na výplatu nemocenského, peněžité pomoci v mateřství nebo dlouhodobého ošetřovného jako osoba samostatně výdělečně činná"⟩,
  ⟨.input, [``decisiveAmount], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_3",
    "za období nároku na výplatu nemocenského se přitom považuje též období prvních 14 kalendářních dnů"⟩,
  ⟨.rule, [``decisiveTwelfth], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_3",
    "Dvanáctina uvedená ve větě první se zaokrouhluje na celé koruny směrem nahoru."⟩,
  ⟨.excluded, [``participates], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_4",
    "je v kalendářním roce účastna pojištění, jestliže se přihlásila k účasti na pojištění za tento rok"⟩,
  ⟨.excluded, [``participates], "sb-1995-155_2026-11-01", "norma/cast_2/hlava_2/dil_2/par_10/odst_7",
    "Osoba samostatně výdělečně činná je v kalendářním roce účastna pojištění po dobu, po kterou je poplatníkem v paušálním režimu."⟩
]

end CzLaw.SocialniPojistne.Osvc
