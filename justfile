set shell := ["bash", "-euo", "pipefail", "-c"]

bulk := ".tmp/esel/.bulk"

# sestavi model a overi vsechny vety
build:
    lake build

# build + kontrola citaci + overeni nalezu + ukazkove varianty
check: build
    python3 -I tools/check_quotes.py
    python3 -BEs tools/test_esel_extract.py
    python3 -BEs tools/findings.py
    lake exe dpfo examples/varianty.json

# stahne a overi vsechny exporty vydani v manifestu
fetch:
    python3 -BEs tools/source_manifest.py fetch --bulk "{{bulk}}"

# znovu vytahne zneni podle manifestu z overenych exportu
sources:
    python3 -BEs tools/source_manifest.py build --bulk "{{bulk}}"
