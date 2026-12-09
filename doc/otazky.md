# Otevřené výkladové otázky

Místa, kde text zákona připouští víc čtení a model si musel vybrat. U každé otázky je ustanovení, obě čtení,
volba modelu a dopad. Odpověď odborníka se zapracuje do modelu a otázka se odsud smaže.

## 1. „Příjem podle § 6 nebo 7“ pro nárok na daňový bonus (§ 35c odst. 4)

> Daňový bonus může uplatnit poplatník, který ve zdaňovacím období měl příjem podle § 6 nebo 7 alespoň ve výši
> šestinásobku minimální mzdy.

- **Čtení A (model):** součet příjmů podle § 6 a § 7.
- **Čtení B:** šestinásobek musí dosáhnout příjem z jednoho z paragrafů.
- **Dopad:** jen u smíšených příjmů, kdy je každá složka pod 134 400 Kč a součet činí alespoň 134 400 Kč. Při 67 200 Kč ze zaměstnání a 67 200 Kč ze živnosti model přizná roční bonus 15 204 Kč na jedno dítě. Věta
  `bonus_threshold_cliff` platí podle obou čtení (počítá jen se zaměstnáním).

## 2. Co se počítá do limitu 100 000 Kč u cenných papírů a kryptoaktiv (§ 4 odst. 1 písm. t a zj)

Vyřešeno 9. 12. 2026. Finanční správa posuzuje u cenných papírů nejdřív roční úhrn a potom dobu držby. Pro kryptoaktiva používá model stejný postup podle písm. zj) a zk). U dlouhodobého prodeje za 90 000 Kč a krátkodobého za 20 000 Kč se testuje 110 000 Kč. Při pořizovací ceně krátkodobé pozice 12 000 Kč vstoupí do § 10 její zisk 8 000 Kč. Věty o jediném prodeji mají v obou testech stejné vstupy. [Finanční správa](https://financnisprava.gov.cz/cs/dane/dane/dan-z-prijmu/fyzicke-osoby/ostatni), [Komora daňových poradců](https://www.kdpcr.cz/pro-media/temata-a-komentare/prodali-jste-kryptomeny-jak-se-pocita-casovy-test-pro-danove-osvobozeni)

## 3. Slevy podle § 35ba snižují daň nejvýš na nulu

Model počítá daň po slevách jako `max(daň § 16 − slevy, 0)`. Zákon to výslovně neříká; vyplývá to nepřímo
z § 35c odst. 2 a 3 (zvýhodnění se uplatní do výše „daně vypočtené podle § 16 snížené o slevy“, bonus vzniká jen
ze zvýhodnění). Je někde výslovná opora?

## 4. Základ pro 2 % a 30 % u darů (§ 15 odst. 1)

Model bere základ daně podle § 5 (součet dílčích základů, před odečtením ostatních nezdanitelných částí), včetně
§ 6. Odpovídá to praxi?

## 5. Kryptoaktiva jako druh příjmu v § 10

GFŘ řadí soukromý převod kryptoměny mimo podnikání mezi úplatné převody jiné věci podle § 10 odst. 1 písm. b) bodu 3. Model v této skupině přijímá pouze kryptoaktiva. Za rok sečte příjmy a uznatelné výdaje všech jejich zdanitelných převodů a až potom omezí ztrátu podle § 10 odst. 4. Cenné papíry jsou samostatná skupina podle bodu 2. [Informace GFŘ k transakcím s kryptoměnami, část 3](https://financnisprava.gov.cz/assets/cs/prilohy/d-seznam-dani/Info_kryptomeny_GFR.pdf)

**Otevřeno.** Které další zdanitelné převody jiných věcí patří pro § 10 odst. 4 do téhož druhu příjmu? Při budoucím rozšíření je třeba rozhodnout rozsah skupiny před započtením výdajů. Samostatné omezení ztráty na každé jednotlivé věci může změnit základ.

## 6. Které znění platí pro rok 2026

Model vychází ze znění od 1. 8. 2026; v části první se během roku 2026 měnil jen § 15b. Znění od 1. 1. 2027
přidává slevy v § 35ba odst. 1 písm. f) až h) a mění § 16ab a § 35c odst. 4. Zda se některé z těchto změn
použijí už za zdaňovací období 2026, určují přechodná ustanovení novely, která konsolidovaný text neobsahuje.

## 7. Osiřelý odkaz v § 35c odst. 7

„Maximální výše daňového bonusu podle odstavce 3 zůstává zachována“, ale odstavec 3 maximum od 1. 1. 2021
neobsahuje (`tools/findings.py`). Model bonus neomezuje. Je o tom něco známo, třeba v důvodové zprávě novely,
která maximum zrušila?
