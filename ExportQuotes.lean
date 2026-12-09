import CzLaw

open Lean in
def main : IO Unit :=
  IO.println (Json.mkObj [
    ("quotes", toJson CzLaw.allQuotes),
    ("values", Json.mkObj (CzLaw.lawValues.map fun (name, values) => (name, toJson values)))]).compress
