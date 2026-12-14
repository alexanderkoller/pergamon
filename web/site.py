"""Generate one edition's files, or assemble the website from them."""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib

from runtime import build as runtime

web = Path(__file__).resolve().parent
repo = web.parent
dist = web / "dist"


def generate(root, out):
    """Use the same generator for a release and the ephemeral development manual."""
    edition = out.name
    if edition != "dev":
        version = tomllib.loads((root / "typst.toml").read_text())["package"]["version"]
        if edition != version:
            raise ValueError(f"Expected Pergamon {edition}, found {version}")
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [
            "typst",
            "compile",
            "--root",
            root,
            "--features",
            "html",
            "--input",
            "edition=" + edition,
            root / "web/content.typ",
            out / "manual.html",
        ],
        check=True,
    )
    for tool in ("examples", "builder"):
        subprocess.run([sys.executable, web / tool / "build.py", root, out], check=True)
    runtime.generate(root, out)


def freeze(version):
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", version):
        raise ValueError("Expected a release version")
    with tempfile.TemporaryDirectory() as work:
        snapshot = Path(work) / version
        generate(repo, snapshot)
        shutil.copytree(snapshot, web / "versions" / version, dirs_exist_ok=True)


def assemble(snapshot, out, versions, latest, notices):
    version = snapshot.name
    schema = json.loads((snapshot / "schema.json").read_text())
    if ("dev" if schema["dev"] else schema["version"]) != version:
        raise ValueError(f"Wrong schema in {snapshot}")
    builder = out / "builder"
    builder.mkdir(parents=True, exist_ok=True)
    assets = "" if out == dist else "../"
    shell = subprocess.check_output(
        [
            "typst",
            "compile",
            "--root",
            repo,
            "--features",
            "html",
            "--format",
            "html",
            "--input",
            "edition=" + version,
            "--input",
            "assets=" + assets,
            "--input",
            "versions=" + ",".join(versions),
            web / "index.typ",
            "-",
        ],
        text=True,
    )
    slot = '<div id="manual-content"></div>'
    if shell.count(slot) != 1:
        raise ValueError("Missing manual slot in web/index.typ")
    (out / "index.html").write_text(
        shell.replace(slot, (snapshot / "manual.html").read_text())
    )
    for name in ("examples.json", "illustrations.json.gz"):
        shutil.copy(snapshot / name, out)
    shutil.copy(snapshot / "schema.json", builder)
    options = []
    for other in versions:
        label = "Development" if other == "dev" else "v" + other
        path = "" if other == latest else other + "/"
        href = "" if version == other else "../" + assets + path + "builder/"
        selected = " selected" if version == other else ""
        options.append(f'<option value="{href}"{selected}>{label}</option>')
    template = (web / "builder/index.html").read_text()
    (builder / "index.html").write_text(
        template.replace("$assets/", "../" + assets).replace(
            "$editions", "".join(options)
        )
    )
    runtime.deploy(snapshot, out, dist / "runtime", notices)
    if version != "dev":
        shutil.copy(repo / f"docs/pergamon-{version}.pdf", out / "pergamon.pdf")


def build():
    latest = (web / "release.txt").read_text().strip()
    releases = [
        p.name
        for p in (web / "versions").iterdir()
        if p.is_dir() and re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", p.name)
    ]
    if latest not in releases:
        raise ValueError(f"Missing release web/versions/{latest}")
    versions = sorted(
        releases, key=lambda v: tuple(map(int, v.split("."))), reverse=True
    ) + ["dev"]
    notices = runtime.shared_assets(dist / "runtime")
    assets = dist / "builder-assets"
    assets.mkdir(exist_ok=True)
    for name in ("app.js", "controls.js", "style.css"):
        shutil.copy(web / "builder" / name, assets)
    for version in releases:
        snapshot = web / "versions" / version
        assemble(snapshot, dist / version, versions, latest, notices)
        if version == latest:
            assemble(snapshot, dist, versions, latest, notices)
    with tempfile.TemporaryDirectory() as work:
        dev = Path(work) / "dev"
        generate(repo, dev)
        assemble(dev, dist / "dev", versions, latest, notices)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--freeze", metavar="VERSION")
    args = parser.parse_args()
    if args.freeze:
        freeze(args.freeze)
    else:
        build()
