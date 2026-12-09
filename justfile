set shell := ["bash", "-euo", "pipefail", "-c"]

bulk := ".tmp/esel/.bulk"

# sestavi model a overi vsechny vety
build:
    lake build

# build + kontrola citaci + overeni nalezu + ukazkove varianty
check: build
    python3 -I tools/check_quotes.py
    python3 -BEs tools/test_esel_extract.py
    python3 -I tools/findings.py
    lake exe dpfo examples/varianty.json

# stahne exporty otevrenych dat e-Sbirky, ze kterych cerpa `sources` (asi 1,8 GB)
fetch:
    mkdir -p {{bulk}}
    for f in 003PravniAktZneniFragment 004PravniAktFragment; do \
      curl -sS -o {{bulk}}/$f.json.gz https://opendata.eselpoint.cz/datove-sady-esbirka/$f.json.gz; done

# znovu vytahne pouzite predpisy z exportu do sources/esbirka/
sources:
    python3 -BEs tools/esel_extract.py --bulk {{bulk}} --out .tmp/esel/out \
      --act sb/1992/586 --act sb/2009/280 --act sb/1992/589 --act sb/1992/592 \
      --act sb/2026/180 --act sb/2025/360 --act sb/2020/386 --act sb/2022/128 --act sb/2025/356 --act sb/2025/365
    python3 -BEs tools/law_text.py .tmp/esel/out sources/esbirka
