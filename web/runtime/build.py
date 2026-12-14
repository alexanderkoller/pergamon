"""Mount exactly the manual edition and its dependencies in a browser filesystem."""
import gzip
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tomllib

here = Path(__file__).resolve().parent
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


def generate(root, out):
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
            for path in sorted(folder.rglob("*")):
                if path.suffix in (".typ", ".wasm"):
                    bundle(path, prefix + str(path.relative_to(folder)))
            licenses.extend((spec, path) for path in folder.glob("LICENSE*"))
        return '"' + imports[spec] + '"'

    def bundle(path, target):
        if path.suffix == ".wasm":
            files[target] = None
        else:
            files[target] = re.sub(
                r'(?m)^#import\s+"@([\w/-]+:[\d.]+)"',
                lambda m: "#import " + resolve(m),
                path.read_text(),
            )

    for path in [root / "lib.typ", *sorted((root / "src").glob("*.typ"))]:
        bundle(path, "/" + str(path.relative_to(root)))
    for name in ("preview.typ", "sample.bib"):
        bundle(here.parent / "builder" / name, "/web/builder/" + name)
    files["/parser.typ"] = (
        '#import "'
        + next(v for k, v in imports.items() if "/citegeist:" in k)
        + '": load-bibliography'
    )
    notices = [name + "\n" + path.read_text() for name, path in licenses]
    data = json.dumps(dict(files=files, licenses=notices), ensure_ascii=False)
    (out / "sources.json.gz").write_bytes(gzip.compress(data.encode(), mtime=0))


def shared_assets(shared):
    shared.mkdir(parents=True, exist_ok=True)
    licenses = []
    for asset in (here.parent / "node_modules/@myriaddreamin").glob("*/pkg/typst_ts_*"):
        if asset.suffix in (".mjs", ".wasm"):
            shutil.copy(asset, shared)
    assert (shared / "typst_ts_web_compiler_bg.wasm").exists(), "Run npm ci in web"
    # Byte counts from fetch are decoded even when Pages uses compression.
    wasm_size = (shared / "typst_ts_web_compiler_bg.wasm").stat().st_size
    worker = (here / "worker.js").read_text()
    (shared / "worker.js").write_text(worker.replace("COMPILER_BYTES", str(wasm_size)))
    for name in ("client.js", "gzip.js"):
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
    return "\n\n".join(name + "\n" + path.read_text() for name, path in licenses)


def deploy(snapshot, out, shared, notices):
    sources = snapshot / "sources.json.gz"
    with gzip.open(sources) as stream:
        bundle = json.load(stream)
    for target, source in bundle["files"].items():
        if source is not None:
            continue
        # Resolve the original package version once for all editions using it.
        _, _, namespace, name, version, *path = target.split("/")
        dest = shared / target.lstrip("/")
        plugin = packages[namespace].joinpath(namespace, name, version, *path)
        if not plugin.exists() and namespace == "preview":
            spec = f"@preview/{name}:{version}"
            subprocess.run(
                ["typst", "eval", '{ import "' + spec + '"; none }'], check=True
            )
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy(plugin, dest)
    (out / "packages").mkdir(exist_ok=True)
    shutil.copy(sources, out / "packages")
    licenses = bundle["licenses"]
    (out / "builder/licenses.txt").write_text("\n\n".join([*licenses, notices]))
