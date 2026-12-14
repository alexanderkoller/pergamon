"""Build one edition from the same package tree used to typeset the manual."""
import json
import shutil
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path

here = Path(__file__).resolve().parent
root, out = map(Path.resolve, map(Path, sys.argv[1:3]))
out.mkdir(exist_ok=True, parents=True)
dev = out.name == "dev"
version = tomllib.loads((root / "typst.toml").read_text())["package"]["version"]
with tempfile.TemporaryDirectory(dir=root) as tmp:
    schema = Path(tmp) / "schema.typ"
    shutil.copy(here / schema.name, schema)
    functions = json.loads(
        subprocess.check_output(
            [
                "typst",
                "eval",
                "--root",
                root,
                "--in",
                schema,
                "--format",
                "json",
                "query(<schema>).first().value",
            ]
        )
    )
for name in [
    "reference",
    "citation-authoryear",
    "citation-numeric",
    "citation-alphabetic",
]:
    assert functions["format-" + name], name
(out / "schema.json").write_text(
    json.dumps(dict(functions=functions, dev=dev, version=version)) + "\n"
)
