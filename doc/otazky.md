# Otevřené výkladové otázky

Místa, kde text zákona připouští víc čtení a model si musel vybrat. U každé otázky je ustanovení, obě čtení,
volba modelu a dopad. Odpověď odborníka se zapracuje do modelu a otázka se odsud smaže.

## 1. „Příjem podle § 6 nebo 7“ pro nárok na daňový bonus (§ 35c odst. 4)

> Daňový bonus může uplatnit poplatník, který ve zdaňovacím období měl příjem podle § 6 nebo 7 alespoň ve výši
> šestinásobku minimální mzdy.

- **Čtení A (model):** součet příjmů podle § 6 a § 7.
- **Čtení B:** šestinásobek musí dosáhnout příjem z jednoho z paragrafů.
- **Dopad:** jen u smíšených příjmů, kdy je každá složka pod 134 400 Kč a součet nad. Věta
  `bonus_threshold_cliff` platí podle obou čtení (počítá jen se zaměstnáním).

## 2. Co se počítá do limitu 100 000 Kč u cenných papírů a kryptoaktiv (§ 4 odst. 1 písm. t a zj)

> příjmy z úplatného převodu cenných papírů, pokud jejich úhrn u poplatníka nepřesáhne ve zdaňovacím období
> částku 100 000 Kč

- **Čtení A (model):** do úhrnu se počítají jen příjmy, které neosvobodil časový test (písm. u, zk).
- **Čtení B (doslovné):** úhrn tvoří všechny příjmy z převodu cenných papírů, i ty osvobozené časovým testem.
  Kdo prodá dlouhodobě držené cenné papíry za víc než 100 000 Kč, ztratí osvobození i pro krátkodobé obchody.
- **Dopad:** věty `securities_cliff`, `crypto_cliff` a `securities_break_even` platí za čtení A; podle čtení B
  by u poplatníka, který zároveň prodal dlouhodobé cenné papíry, neplatily.
- Model nemá strop 40 mil. Kč pro osvobození kryptoaktiv časovým testem (§ 4 odst. 3).

## 3. Slevy podle § 35ba snižují daň nejvýš na nulu

Model počítá daň po slevách jako `max(daň § 16 − slevy, 0)`. Zákon to výslovně neříká; vyplývá to nepřímo
z § 35c odst. 2 a 3 (zvýhodnění se uplatní do výše „daně vypočtené podle § 16 snížené o slevy“, bonus vzniká jen
ze zvýhodnění). Je někde výslovná opora?

## 4. Základ pro 2 % a 15 % u darů (§ 15 odst. 1)

Model bere základ daně podle § 5 (součet dílčích základů, před odečtením ostatních nezdanitelných částí), včetně
§ 6. Odpovídá to praxi?

## 5. Kryptoaktiva jako druh příjmu v § 10

Model bere příjmy z převodu kryptoaktiv jako samostatný druh příjmu, takže se ztráta (§ 10 odst. 4) nezapočítá
s cennými papíry ani s jinými věcmi. Patří kryptoaktiva pod „jiné věci“ (§ 10 odst. 1 písm. b) bod 3) spolu
s dalšími movitými věcmi?

## 6. Které znění platí pro rok 2026

Model vychází ze znění od 1. 8. 2026; v části první se během roku 2026 měnil jen § 15b. Znění od 1. 1. 2027
přidává slevy v § 35ba odst. 1 písm. f) až h) a mění § 16ab a § 35c odst. 4. Zda se některé z těchto změn
použijí už za zdaňovací období 2026, určují přechodná ustanovení novely, která konsolidovaný text neobsahuje.

## 7. Osiřelý odkaz v § 35c odst. 7

„Maximální výše daňového bonusu podle odstavce 3 zůstává zachována“, ale odstavec 3 maximum od 1. 1. 2021
neobsahuje (`tools/findings.py`). Model bonus neomezuje. Je o tom něco známo, třeba v důvodové zprávě novely,
která maximum zrušila?
