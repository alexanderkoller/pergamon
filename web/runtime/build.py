"""Mount exactly the manual edition and its dependencies in a browser filesystem."""
import json
import os
from pathlib import Path
import re
import shutil
import sys
import tomllib

here = Path(__file__).resolve().parent
root, out = map(Path.resolve, map(Path, sys.argv[1:3]))
out.mkdir(exist_ok=True, parents=True)
shared = here.parent / "dist/runtime"
shared.mkdir(exist_ok=True, parents=True)
for asset in (here.parent / "node_modules/@myriaddreamin").glob("*/pkg/typst_ts_*"):
    if asset.suffix in (".mjs", ".wasm"):
        shutil.copy(asset, shared)
assert (shared / "typst_ts_web_compiler_bg.wasm").exists(), "Run npm ci in web"
home = Path.home()
mac = sys.platform == "darwin"
cache = (
    home / "Library/Caches"
    if mac
    else Path(os.getenv("XDG_CACHE_HOME", home / ".cache"))
)
data = (
    home / "Library/Application Support"
    if mac
    else Path(os.getenv("XDG_DATA_HOME", home / ".local/share"))
)
packages = dict(
    preview=Path(os.getenv("TYPST_PACKAGE_CACHE_PATH", cache / "typst/packages")),
    local=Path(os.getenv("TYPST_PACKAGE_PATH", data / "typst/packages")),
)
files = {}
licenses = [("Pergamon", root / "LICENSE")]
imports = {}


def resolve(match):
    spec = match[1]
    if spec not in imports:
        name, version = spec.split(":")
        folder = packages[name.split("/")[0]] / name / version
        entry = tomllib.loads((folder / "typst.toml").read_text())["package"][
            "entrypoint"
        ]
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
        files[target] = re.sub(
            r'(?m)^#import\s+"@([\w/-]+:[\d.]+)"',
            lambda m: "#import " + resolve(m),
            path.read_text(),
        )


for path in [root / "lib.typ", *(root / "src").glob("*.typ")]:
    bundle(path, "/" + str(path.relative_to(root)))
for name in ("preview.typ", "sample.bib"):
    bundle(here.parent / "builder" / name, "/web/builder/" + name)
files["/parser.typ"] = (
    '#import "'
    + next(v for k, v in imports.items() if "/citegeist:" in k)
    + '": load-bibliography'
)
(out / "sources.json").write_text(json.dumps(files))
for name in ("worker.js", "client.js"):
    shutil.copy(here / name, shared)
modules = here.parent / "node_modules"
for pattern in (
    "@codemirror/*",
    "@lezer/*",
    "codemirror",
    "fflate",
    "crelt",
    "style-mod",
    "w3c-keyname",
    "@marijn/find-cluster-break",
):
    for path in sorted(modules.glob(pattern + "/LICENSE*")):
        licenses.append((str(path.parent.relative_to(modules)), path))
licenses.append(
    ("typst.ts web compiler and renderer · Apache-2.0", here / "Apache-2.0.txt")
)
(out.parent / "builder/licenses.txt").write_text(
    "\n\n".join(name + "\n" + path.read_text() for name, path in licenses)
)
