# Výkladové otázky a rozhodnutí

U otevřených otázek uvádíme volbu modelu a její dopad. Vyřešené otázky uchováváme s datem rozhodnutí a zdrojem.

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

Vyřešeno 9. 12. 2026. Podle § 35c odst. 2 se sleva na dítě uplatní do výše daně po předchozích slevách. Pokyny k přiznání za rok 2026 pro řádek 71 výslovně předepisují při záporném rozdílu nulu. To odpovídá výpočtu `max(daň § 16 − slevy, 0)`. [§ 35c odst. 2](../sources/esbirka/sb-1992-586/2026-08-01.md), [pokyny, ř. 71](https://www.zakonyprolidi.cz/disk/cs/file/2025/2025c386z0386p002u002.pdf)

## 4. Základ pro 2 % a 30 % u darů (§ 15 odst. 1)

Vyřešeno 9. 12. 2026. § 15 odst. 1 vztahuje dolní hranici darů k základu daně. Podle řádku 46 se obě procentní hranice počítají ze základu na řádku 42, včetně zaměstnání a před dalšími odpočty. Zvýšený strop pro rok 2026 stanoví zákon č. 128/2022 Sb. [§ 15 odst. 1](../sources/esbirka/sb-1992-586/2026-08-01.md), [§ 1 zvláštního zákona](../sources/esbirka/sb-2022-128/2025-02-11.md), [pokyny, ř. 46](https://www.zakonyprolidi.cz/disk/cs/file/2025/2025c386z0386p002u002.pdf)

## 5. Kryptoaktiva jako druh příjmu v § 10

GFŘ řadí soukromý převod kryptoměny mimo podnikání mezi úplatné převody jiné věci podle § 10 odst. 1 písm. b) bodu 3. Model v této skupině přijímá pouze kryptoaktiva. Za rok sečte příjmy a uznatelné výdaje všech jejich zdanitelných převodů a až potom omezí ztrátu podle § 10 odst. 4. Cenné papíry jsou samostatná skupina podle bodu 2. [Informace GFŘ k transakcím s kryptoměnami, část 3](https://financnisprava.gov.cz/assets/cs/prilohy/d-seznam-dani/Info_kryptomeny_GFR.pdf)

**Otevřeno.** Které další zdanitelné převody jiných věcí patří pro § 10 odst. 4 do téhož druhu příjmu? Při budoucím rozšíření je třeba rozhodnout rozsah skupiny před započtením výdajů. Samostatné omezení ztráty na každé jednotlivé věci může změnit základ.

## 6. Které znění platí pro rok 2026

Vyřešeno 9. 12. 2026 pro kalendářní rok 2026.

- Zákon č. 180/2026 Sb. mění mimo jiné § 16ab a přidává slevy podle § 35ba odst. 1 písm. f) až h). Účinnost těchto změn nastává 1. 1. 2027. Podle § 31 bodu 1 se na dříve započaté období použije dosavadní znění. Výpočet za rok 2026 proto používá původní slevy. [Přechodné ustanovení a § 36](../sources/esbirka/sb-2026-180/2027-01-01.md)
- Změnu § 35c odst. 4 přináší zákon č. 360/2025 Sb., čl. VI bod 33. Čl. XXXIV písm. f) váže tento bod na 1. 1. 2027. Pro příjmový test bonusu za rok 2026 platí dosavadní výjimka pro postup podle § 36 odst. 6 nebo 7. [Novelizační bod a účinnost](../sources/esbirka/sb-2025-360/2027-01-01.md)

## 7. Osiřelý odkaz v § 35c odst. 7

„Maximální výše daňového bonusu podle odstavce 3 zůstává zachována“, ale odstavec 3 maximum od 1. 1. 2021
neobsahuje. Kontrola ověřuje odstranění původního stropu 60 300 Kč, celé nové znění odstavce 3 a odkaz
v odstavci 7 ve všech 30 zněních od 3. 11. 2020 do 1. 1. 2027. [Přehled verzí a doslovná znění](../sources/esbirka/bonus-history.json)

Model bonus neomezuje. Zabývala se osiřelým odkazem například důvodová zpráva k novele, která strop zrušila?

## 8. Souběh starých a nových úvěrů na bydlení (§ 15 odst. 4)

Přechodné ustanovení zákona č. 386/2020 Sb. ponechává bytovým potřebám obstaraným před 1. 1. 2021 dosavadní limit
300 000 Kč. Souběh s novým úvěrem výslovně neřeší. Podle metodiky Finanční správy se nejdřív uplatní nové úvěry do
150 000 Kč a součet úroků ze všech úvěrů do 300 000 Kč. Model tento postup přebírá. [Informace Finanční správy](https://financnisprava.gov.cz/assets/cs/prilohy/d-seznam-dani/Informace-ke-zmene-vyse-limitu-uhrnne-castky-uroku.pdf), [čl. IV body 3 a 4](../sources/esbirka/sb-2020-386/2021-01-01.md)

**Otevřeno.** Jak se společný strop krátí, když domácnost platila úroky jen po část roku? Metodika uvádí jen
celoroční příklady. Dosavadní § 15 odst. 4 krátí „tuto maximální částku“ na dvanáctiny „za každý měsíc placení
úroků“. [Znění k 3. 11. 2020](../sources/esbirka/sb-1992-586/2020-11-03.md)

- **Čtení A (model):** strop 300 000 Kč se krátí podle počtu měsíců, ve kterých domácnost platila úroky
  z kteréhokoli úvěru. Vstup `urokyDomacnostMesicu` tento počet udává. Bez něj knihovna předpokládá úplný překryv
  obou období, CLI údaj při souběhu po část roku vyžaduje.
- **Čtení B:** krátí se jen limit každého režimu zvlášť a společný strop zůstává 300 000 Kč.
- **Dopad:** jen při souběhu, kdy oba úvěry trvaly kratší dobu než rok. Při šesti společných měsících, úrocích
  75 000 Kč z nového a 150 000 Kč ze starého úvěru dává čtení A odpočet 150 000 Kč a čtení B 225 000 Kč. Navazují-li
  obě období na sebe, vychází 225 000 Kč podle obou čtení (věta `mixed_interest_partial_year`).
