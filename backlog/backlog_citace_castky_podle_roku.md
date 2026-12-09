# [backlog_citace_castky_podle_roku] Vazba částky na správný rok v kontrole citací

- Lean exportuje hodnoty ročního parametru jako seznam. Kontrola částek připustí kteroukoli hodnotu doloženou citacemi téže deklarace. U syntetického parametru se 100 Kč pro první rok a 200 Kč pro druhý přijala i prohozené pořadí. Výpočet dnes podporuje jediný rok. [Export z Leanu](../CzLaw/Quote.lean) · [Kontrola částek](../tools/check_quotes.py)
- U ročních parametrů zachovat v exportu období a svázat je s příslušnou citací. U parametrů stanovených předem rozlišit rok použití a datum účinnosti zdrojového předpisu. Tuto vazbu využijí [paušální zálohy pro rok 2027](backlog_pausalni_zalohy_2027.md).
- Správně přiřazená dvojice projde, prohození 100 a 200 Kč označí obě chybná období i při přítomnosti obou úryvků. Stejná částka doložená pro obě období projde.
- Zdroj položky je bod 5 rešerše z 9. 12. 2026. Odhad pracnosti je střední. [Stávající testy kontrol](../tools/test_check_quotes.py) · [Parametry roku 2026](../CzLaw/Zdp/Dpfo/Params.lean)
