# [backlog_saldo_bezne_dpfo] Doplatek nebo přeplatek v běžném přiznání

- Běžná varianta dnes vypíše roční daň. Zálohy skutečně sražené zaměstnavatelem či zaplacené poplatníkem a již vyplacené měsíční bonusy umí vypořádat jen cesta přes nesplněnou paušální daň. [Výpočet variant](../Main.lean) · [Dosavadní vypořádání](../CzLaw/Zdp/PausalniRezim/Model.lean)
- Zpřístupnit společný výpočet salda DPFO i v běžné variantě. U částek z potvrzení zaměstnavatele zohlednit dříve vrácený přeplatek. Rozlišit výslovně nulovou platbu a chybějící údaje.
- Mzda 600 000 Kč a pouze základní sleva dávají roční daň 59 160 Kč. Při sražených zálohách 60 000 Kč má řádek 91 ukázat přeplatek 840 Kč, při nulových platbách doplatek 59 160 Kč. Bez údajů o platbách má být saldo neurčené.
- Zdroj položky je bod 1 rešerše z 9. 12. 2026. Odhad pracnosti je malý. [Pokyny k přiznání za rok 2026, oddíl 7](https://financnisprava.gov.cz/assets/tiskopisy/5405-1_34.pdf) · [§ 35c odst. 12 a § 38a ZDP](../sources/esbirka/sb-1992-586/2026-08-01.md)
