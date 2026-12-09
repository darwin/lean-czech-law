import CzLaw

def main : IO Unit := IO.println (Lean.toJson CzLaw.allQuotes).compress
