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


def generate(root, out, *, preview=False):
    """Use the same generator for a release and the ephemeral development manual."""
    edition = out.name
    if edition != "dev":
        version = tomllib.loads((root / "typst.toml").read_text())["package"]["version"]
        if edition != version:
            raise ValueError(f"Expected Pergamon {edition}, found {version}")
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run([
        "typst", "compile", "--root", root, "--features", "html",
        "--input", "edition=" + edition, root / "web/content.typ", out / "manual.html",
    ], check=True)
    for tool in ("examples", "builder"):
        command = [sys.executable, web / tool / "build.py", root, out]
        if preview and tool == "examples":
            command.append("--skip-validation")
        subprocess.run(command, check=True)
    runtime.generate(root, out)


def freeze(version):
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", version):
        raise ValueError("Expected a release version")
    with tempfile.TemporaryDirectory() as work:
        snapshot = Path(work) / version
        generate(repo, snapshot)
        shutil.copytree(snapshot, web / "versions" / version, dirs_exist_ok=True)


def assemble(snapshot, out, versions, latest, notices, dist):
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
    document = shell.replace(slot, (snapshot / "manual.html").read_text())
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
    return document


def shared_assets(dist):
    notices = runtime.shared_assets(dist / "runtime")
    for name in ("site.css", "manual.css", "manual.js", "pergamon-altar.svg"):
        shutil.copy(web / name, dist)
    shutil.copytree(web / "fonts", dist / "fonts", dirs_exist_ok=True)
    assets = dist / "builder-assets"
    assets.mkdir(exist_ok=True)
    for name in ("app.js", "controls.js", "style.css"):
        shutil.copy(web / "builder" / name, assets)
    subprocess.run([
        web / "node_modules/.bin/esbuild", web / "examples/editor.js",
        "--bundle", "--format=esm", "--minify", "--legal-comments=linked",
        "--outfile=" + str(dist / "runtime/editor.js"),
    ], check=True)
    return notices


def build(dist, *, preview=False, initial=True, notices=None):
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
    if notices is None:
        notices = shared_assets(dist)
    manuals = {}
    if initial:
        for version in releases:
            snapshot = web / "versions" / version
            manuals[version] = assemble(snapshot, dist / version, versions, latest, notices, dist)
            if version == latest:
                manuals[""] = assemble(snapshot, dist, versions, latest, notices, dist)
    with tempfile.TemporaryDirectory() as work:
        dev = Path(work) / "dev"
        generate(repo, dev, preview=preview)
        manuals["dev"] = assemble(dev, dist / "dev", versions, latest, notices, dist)
    subprocess.run(
        ["node", web / "pages.mjs", dist], input=json.dumps(manuals), text=True, check=True
    )
    return notices


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--freeze", metavar="VERSION")
    mode.add_argument("--watch", action="store_true")
    parser.add_argument("--port", type=int, default=8795)
    args = parser.parse_args()
    if args.freeze:
        freeze(args.freeze)
    elif args.watch:
        from watch import serve
        serve(args.port, build)
    else:
        build(web / "dist")
