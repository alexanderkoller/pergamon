"""Compile the exact listings marked by manual.example for one edition."""
from html import unescape
from pathlib import Path
import argparse
import gzip
import json
import re
import subprocess
import tempfile
import tomllib

cli = argparse.ArgumentParser(description=__doc__)
cli.add_argument("root", type=Path)
cli.add_argument("output", type=Path)
cli.add_argument("--skip-validation", action="store_true")
args = cli.parse_args()
root, output = args.root.resolve(), args.output.resolve()
version = tomllib.loads((root / "typst.toml").read_text())["package"]["version"]
package = "lib.typ" if output.name == "dev" else "@preview/pergamon:" + version
examples = []


def collect_program(match):
    # Keep full programs out of the initial page and load them on demand.
    spec = json.loads(unescape(match[1]))
    assert spec["package"] == package
    examples.append(spec)
    return f'data-example="{len(examples) - 1}"'


# Typst gives each glyph a stable ID. Only extract complete glyph symbols,
# leaving other definitions, links and layout markup untouched.
glyph = re.compile(r'<symbol id="(g[0-9A-F]+)"[^>]*>.*?</symbol>', re.DOTALL)


def extract_figures(html):
    symbols = {}
    figures = []

    def collect(match):
        if symbols.setdefault(match[1], match[0]) != match[0]:
            raise ValueError(f"Conflicting glyph {match[1]}")
        return ""

    def placeholder(match):
        # Preserve the viewBox, dimensions and style to reserve the exact space.
        figures.append(glyph.sub(collect, match[2]))
        return f'{match[1]} data-illustration="{len(figures) - 1}"></svg>'

    html = re.sub(r"(<svg\b[^>]*)>(.*?)</svg>", placeholder, html, flags=re.DOTALL)
    data = json.dumps(dict(symbols="".join(symbols.values()), figures=figures))
    (output / "illustrations.json.gz").write_bytes(gzip.compress(data.encode(), mtime=0))
    return html


index = output / "manual.html"
html = index.read_text()
if "<body>" not in html or "</body>" not in html:
    raise ValueError("Missing manual body")
html = html.split("<body>", 1)[1].split("</body>", 1)[0]
html = re.sub(r'data-program="([^"]*)"', collect_program, html)
assert examples, "No runnable examples found"
if not args.skip_validation:
    with tempfile.TemporaryDirectory(dir=root) as folder:
        tmp = Path(folder)
        for name, spec in enumerate(examples):
            source = spec["main"]
            (tmp / "bibliography.bib").write_text(spec["bib"])
            # Use the same tagged library as the browser, even before publication.
            source = source.replace(f'#import "{package}"', '#import "/lib.typ"')
            (tmp / "main.typ").write_text(source)
            for width in (440, 240):
                page = f"#set page(width: {width}pt, height: auto, margin: 4pt)\n#set text(size: 12pt)\n"
                (tmp / "render.typ").write_text(page + '#include "main.typ"')
                result = subprocess.run(
                    [
                        "typst",
                        "compile",
                        "--root",
                        root,
                        tmp / "render.typ",
                        "--format",
                        "svg",
                        "-",
                    ],
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.PIPE,
                    text=True,
                )
                if result.returncode:
                    raise SystemExit(f"{package} / {name}\n{result.stderr}")
    print(f"{package}: compiled {len(examples)} live examples at two widths")
(output / "examples.json").write_text(
    json.dumps(examples, ensure_ascii=False, indent=2) + "\n"
)
# Encode trailing blanks without changing code samples when Git strips spaces.
html = re.sub(r" +(?=\n)", lambda m: "&#32;" * len(m[0]), html)
index.write_text(extract_figures(html) + "\n")
