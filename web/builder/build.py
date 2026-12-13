"""Build one edition from the same package tree used to typeset the manual."""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path

here = Path(__file__).resolve().parent
root, out = map(Path.resolve, map(Path, sys.argv[1:3]))
out.mkdir(exist_ok=True, parents=True)
dev = root == here.parents[1]
version = tomllib.loads((root / "typst.toml").read_text())["package"]["version"]
with tempfile.TemporaryDirectory(dir=root) as tmp:
    schema = Path(tmp) / "schema.typ"
    shutil.copy(here / schema.name, schema)
    functions = json.loads(subprocess.check_output([
        "typst", "eval", "--root", root, "--in", schema, "--format", "json",
        "query(<schema>).first().value",
    ]))
for name in ["reference", "citation-authoryear", "citation-numeric", "citation-alphabetic"]:
    assert functions["format-" + name], name
(out / "schema.json").write_text(json.dumps(dict(functions=functions, dev=dev, version=version)))

shared = here.parent / "dist/builder-assets"
shared.mkdir(exist_ok=True, parents=True)
for asset in (here / "node_modules/@myriaddreamin").glob("*/pkg/typst_ts_*"):
    if asset.suffix in (".mjs", ".wasm"):
        shutil.copy(asset, shared)
assert (shared / "typst_ts_web_compiler_bg.wasm").exists(), "Run npm ci in web/builder"
home = Path.home()
mac = sys.platform == "darwin"
cache = home / "Library/Caches" if mac else Path(os.getenv("XDG_CACHE_HOME", home / ".cache"))
data = home / "Library/Application Support" if mac else Path(os.getenv("XDG_DATA_HOME", home / ".local/share"))
packages = dict(preview=Path(os.getenv("TYPST_PACKAGE_CACHE_PATH", cache / "typst/packages")),
                local=Path(os.getenv("TYPST_PACKAGE_PATH", data / "typst/packages")))
files = {}
licenses = [("Pergamon", root / "LICENSE")]
imports = {}

def resolve(match):
    spec = match[1]
    if spec not in imports:
        name, version = spec.split(":")
        folder = packages[name.split("/")[0]] / name / version
        entry = tomllib.loads((folder / "typst.toml").read_text())["package"]["entrypoint"]
        prefix = f"/packages/{name}/{version}/"
        imports[spec] = prefix + entry
        for path in folder.rglob("*"):
            if path.suffix in (".typ", ".wasm"):
                bundle(path, prefix + str(path.relative_to(folder)))
        licenses.extend((spec, path) for path in folder.glob("LICENSE*"))
    return '"' + imports[spec] + '"'

def bundle(path, target):
    if path.suffix == ".wasm":
        shutil.copy(path, out / path.name)
        files[target] = None
    else:
        files[target] = re.sub(r'(?m)^#import\s+"@([\w/-]+:[\d.]+)"',
                               lambda m: "#import " + resolve(m), path.read_text())

for path in [root / "lib.typ", *(root / "src").glob("*.typ")]:
    bundle(path, "/" + str(path.relative_to(root)))
for name in ("preview.typ", "sample.bib"):
    bundle(here / name, "/web/builder/" + name)
files["/parser.typ"] = '#import "' + next(v for k,v in imports.items() if "/citegeist:" in k) + '": load-bibliography'
(out / "sources.json").write_text(json.dumps(files))
licenses.append(("typst.ts web compiler and renderer · Apache-2.0", here / "Apache-2.0.txt"))
(out / "licenses.txt").write_text("\n\n".join(name + "\n" + path.read_text() for name,path in licenses))
for name in ("worker.js", "app.js", "controls.js", "style.css"):
    shutil.copy(here / name, shared)
assets = "../../" if dev else "../"
(out / "index.html").write_text((here / "index.html").read_text().replace("$assets/", assets))
