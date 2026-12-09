"""Publikace overene davky do adresare vyhrazeneho generovanym souborum."""

from contextlib import contextmanager
import json
from pathlib import Path
from tempfile import TemporaryDirectory

MANIFEST = Path(__file__).resolve().parents[1] / "sources" / "manifest.json"


@contextmanager
def output_directory(target):
    target = Path(target)
    target.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=target.parent) as temp:
        stage = Path(temp) / "new"
        previous = Path(temp) / "previous"
        stage.mkdir()
        yield stage
        if target.exists():
            target.rename(previous)
        try:
            stage.rename(target)
        except OSError:
            if previous.exists():
                previous.rename(target)
            raise


def manifest():
    return json.loads(MANIFEST.read_text(encoding="utf-8"))


def write_manifest(batch):
    MANIFEST.write_text(json.dumps(batch, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def version_key(entry):
    _, _, _, collection, year, number, version, _ = entry["eli"].split("/")
    return f"{collection}/{year}/{number}", version
