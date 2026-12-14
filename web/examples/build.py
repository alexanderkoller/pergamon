"""Compile the exact listings marked by manual.example for one edition."""
from html.parser import HTMLParser
from pathlib import Path
import gzip
import json
import re
import subprocess
import sys
import tempfile
import tomllib
from textwrap import indent, dedent

root, output = (Path(arg).resolve() for arg in sys.argv[1:])
version = tomllib.loads((root / "typst.toml").read_text())["package"]["version"]
package = "lib.typ" if output.name == "dev" else "@preview/pergamon:" + version
bib = (root / "bibs/bibliography.bib").read_text()
bender = next(
    entry.strip()
    for entry in re.split(r"(?m)(?=^@)", bib)
    if entry.lower().startswith("@inproceedings{bender20:_climb_nlu,")
)
article = """@article{atlas,
  author = {Mira Bell}, year = {2022},
  title = {Reading the city}, journal = {Urban Studies},
  volume = {18}, number = {2}, pages = {41--58}
}"""
book = """@book{maps,
  author = {Kai Chen}, year = {2018},
  title = {Maps of Memory}, publisher = {Meridian Press}
}"""
key = '"bender20:_climb_nlu"'
imports = f'#import "{package}": *\n\n'
setup = imports + '#add-bib-resource(read("bibliography.bib"))\n\n'
section = "#refsection(style: authoryear-style())[\n"
numeric = "#refsection(style: numeric-style())[\n"
cite = f"#cite({key})\n\n"
multiple = f'#cite({key}, "atlas", "maps")\n\n'
end = "\n]"
refs = "\n\n  #print-bibliography()" + end


def document(kind, snippet, bib_override):
    """Return a prefix and suffix around the displayed code, plus the local bib file."""
    prefix, suffix, data = setup, "", bender
    if kind in ("collection", "layout", "bibliography"):
        data = "\n\n".join((bender, article, book))
    if kind == "links":
        data = "\n\n".join((bender, book))
    if kind == "article":
        kind, data = "reference", article
    if bib_override is not None:
        data = bib_override
    if version == "0.8.0" and kind in ("reference", "bibliography", "legacy-highlight"):
        prefix += "#let format-reference = format-reference.with(reference-label: format-citation-authoryear().reference-label)\n"
    if kind == "bib":
        data = snippet
    first = re.search(r"@\w+\s*\{\s*([^,]+),", data)
    if not first:
        raise ValueError(f"No BibTeX entry for {kind}")
    target = json.dumps(first[1].strip())
    if kind == "document":
        prefix = ""
    elif kind == "imports":
        prefix = imports
    elif kind == "style" or kind == "legacy-style":
        style = (
            "style"
            if kind == "style"
            else "(citation-style: style.format-citation, reference-style: format-reference(reference-label: style.reference-label), label-generator: style.label-generator)"
        )
        suffix = f"\n\n#refsection(style: {style})[\n  #citet({target})" + refs
    elif kind == "citation":
        prefix += section
        suffix = refs
    elif kind in ("numeric-print", "print", "layout", "bibliography"):
        prefix += numeric if kind in ("numeric-print", "layout") else section
        if kind != "bibliography":
            prefix += multiple if kind == "layout" else cite
        suffix = end
    elif kind == "reference":
        prefix += "#let custom = "
        suffix = (
            "\n\n"
            + section
            + "  #print-bibliography(show-all: true, format-reference: custom)"
            + end
        )
    elif kind in ("link", "links"):
        comparison = ' and #cite("maps")' if kind == "links" else ""
        suffix = "\n\n" + section + f"  #cite({key})" + comparison + refs
    elif kind == "bib":
        prefix += numeric + f"  #cite({target})" + refs
    elif kind == "legacy-print":
        prefix += (
            "#let style = format-citation-numeric()\n#refsection(format-citation: style.format-citation)[\n"
            + cite
        )
        suffix = end
    elif kind == "legacy-highlight":
        suffix = (
            "\n\n" + section + cite + "#print-bibliography(format-reference: f-r)" + end
        )
    elif kind not in ("body", "collection"):
        raise ValueError(kind)
    # Emit one complete document. Line numbers refer to the unmodified editor
    # source, independent of the preview page settings and the user's fonts.
    if kind == "reference":
        assert snippet.startswith("#")
        snippet = snippet[1:]
    if kind == "bib":
        return dict(
            main=prefix,
            bib=data,
            package=package,
            focus=[prefix.count("\n", 0, prefix.index("#cite(")) + 1] * 2,
        )
    if suffix == end or kind == "citation":
        prefix = prefix.replace("\n#cite(", "\n  #cite(")
        snippet = indent(dedent(snippet), "  ")
    source = prefix + snippet + suffix
    start = prefix.count("\n") + 1
    last = start + snippet.count("\n")
    if kind == "document" and "#refsection(" in source:
        start = source.count("\n", 0, source.index("#refsection(")) + 1
    return dict(main=source, bib=data, package=package, focus=[start, last])


class Listings(HTMLParser):
    def __init__(self):
        super().__init__()
        self.examples = {}

    def handle_starttag(self, tag, attrs):
        info = dict(attrs)
        if "data-example" in info:
            name = info["data-example"]
            assert re.fullmatch("[a-z-]+", name) and name not in self.examples, name
            self.examples[name] = document(
                info["data-kind"],
                json.loads(info["data-source"]),
                json.loads(info.get("data-bib", "null")),
            )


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
parser = Listings()
parser.feed(html)
assert parser.examples, "No runnable examples found"
with tempfile.TemporaryDirectory(dir=root) as folder:
    tmp = Path(folder)
    for name, spec in parser.examples.items():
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
(output / "examples.json").write_text(
    json.dumps(parser.examples, ensure_ascii=False, indent=2) + "\n"
)
# Encode trailing blanks without changing code samples when Git strips spaces.
html = re.sub(r" +(?=\n)", lambda m: "&#32;" * len(m[0]), html)
index.write_text(extract_figures(html) + "\n")
print(f"{package}: compiled {len(parser.examples)} live examples at two widths")
