# [backlog_duvody_nesplneni_pausalni_dane] Všechny důvody nesplnění podmínek paušální daně

- U syntetické živnosti s příjmem 2 000 001 Kč a s dalšími zdanitelnými kapitálovými příjmy 50 001 Kč CLI správně přejde na běžný výpočet. Na řádku důvodu vypíše jen `ne (pism. b)`, přestože příjmy současně přesahují všechna pásma. [Výpis CLI](../Main.lean) · [Posouzení pásma](../CzLaw/Zdp/PausalniRezim/Model.lean)
- Nechat výsledek vedle výše daně nést všechny nesplněné podmínky, které lze rozhodnout ze vstupu. Uvést, které pásmo přicházelo v úvahu. U písmene b) rozlišit příjem ze zaměstnání a překročení úhrnu zdanitelných příjmů podle § 8 až 10.
- Na uvedeném vstupu zobrazit písmena a) i b). Přidat případy, kdy selže jen jedno z nich, a případ, kdy včasné oznámení vyššího pásma vyřeší pouze podmínku a).
- Zdroj položky je bod 9 rešerše z 9. 12. 2026. Odhad pracnosti je malý. [§ 7a odst. 1 písm. a) a b) ZDP](../sources/esbirka/sb-1992-586/2026-08-01.md)
