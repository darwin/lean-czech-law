import CzLaw.Basic
import CzLaw.Quote
import CzLaw.DanovyRad
import CzLaw.Zdp.Dpfo.Params
import CzLaw.Zdp.Dpfo.Model
import CzLaw.Zdp.Dpfo.Theorems
import CzLaw.Zdp.Dpfo.Cliffs
import CzLaw.Zdp.Dpfo.Quotes

namespace CzLaw

def allQuotes : List Quote := Zdp.Dpfo.quotes

run_cmd do
  let env ← Lean.getEnv
  let mut covered : Lean.NameSet := {}
  for q in allQuotes do
    unless env.contains q.id do throwError "Neznama deklarace v citaci: {q.id}"
    if q.text.trimAscii.isEmpty then throwError "Prazdna citace: {q.id}"
    covered := covered.insert q.id
  for (name, _) in env.constants.toList do
    if `CzLaw |>.isPrefixOf name then
      if lawRule.hasTag env name && !covered.contains name then
        throwError "Chybi citace pro {name}"

end CzLaw
