"""Exercise the HTML target, which Tytanic's paged tests don't render."""

from pathlib import Path
import subprocess
from xml.etree import ElementTree


ROOT = Path(__file__).resolve().parents[2]


def render(fixture):
    source = Path(__file__).resolve().parent / fixture / "test.typ"
    html = subprocess.check_output([
        "typst", "compile", "--root", ROOT, "--features", "html",
        "--format", "html", source, "-",
    ], text=True)
    # These fixtures have XML-compatible bodies. The head has HTML void tags.
    return ElementTree.fromstring(html[html.index("<body>"):html.index("</html>")])


if __name__ == "__main__":
    body = render("layout-styles")
    lists = body.findall("ul[@class='bibliography']")
    assert len(lists) == len(body.findall("h2[@class='reference-heading']")) == 3
    links = [a.attrib["href"] for a in body.iter("a")]
    anchors = [s.attrib["id"] for s in body.findall("ul/li/span[@id]")]
    assert len(set(anchors)) == len(anchors) == 9
    assert links == ["#" + anchor for anchor in anchors]
    labels = "span[@class='reference-label']"
    assert [len(ul.findall("li")) for ul in lists] == [3, 3, 3]
    assert [[m.text for m in ul.findall("li/" + labels)] for ul in lists] == [
        [], ["[9]", "[10]", "[11]"], ["[Li20]", "[And21]", "[Xu22]"],
    ]

    flow = render("layout-flow")
    assert flow.find("h2") is None
    highlighted = flow.findall("ul/li/strong")
    assert [row.findtext(labels) for row in highlighted] == ["[8]", "[11]"]
    assert all("Alex Smith" in "".join(row.itertext()) for row in highlighted)
