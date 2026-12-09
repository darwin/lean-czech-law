# [backlog_halere_u_cennych_papiru] Hodnotový test cenných papírů v haléřích

- Přesné mezivýpočty v modelu už existují. CLI ale odmítne i jediný prodej za 100 000,01 Kč, kde jeden haléř mění nárok na osvobození. [Model převodů](../CzLaw/Zdp/Dpfo/Model.lean) · [Hranice podporovaných vstupů](../README.md#poplatník-a-příjmy)
- Přijmout tržbu, související náklady a roční úhrn soukromých převodů cenných papírů s přesností na haléře. Hodnotový test a navazující výpočet provést přesně. Zachovat stávající celočíselný vstup.
- Jediný krátkodobý soukromý prodej s náklady 80 000 Kč je při tržbě 100 000 Kč osvobozen. Při 100 000,01 Kč vstoupí do § 10 zisk 20 000,01 Kč. Stejné výsledky musí platit při rozdělení tržby a nákladů do více krátkodobých převodů téhož druhu.
- Zdroj položky je bod 10 rešerše z 9. 12. 2026. Odhad pracnosti je střední. [§ 4 odst. 1 písm. t) a § 10 ZDP](../sources/esbirka/sb-1992-586/2026-08-01.md) · [Finanční správa k hodnotovému testu](https://financnisprava.gov.cz/cs/dane/dane/dan-z-prijmu/fyzicke-osoby/ostatni)
