"""Annotate the frozen 0.8.0 manual in the release build directory only."""
from pathlib import Path
import re
import sys

# Keep these annotations local to the old tag. New manuals call manual.example.
examples = [
    ("first", "document"),
    ("parts", "document"),
    ("reference", "legacy-print"),
    ("brackets", "legacy-style"),
    ("form", "citation"),
    ("affixes", "citation"),
    ("acl", "legacy-print"),
    None,
    ("bundle", "body"),
    ("section", "imports"),
    ("author", "reference"),
    ("volume", "article"),
    ("color", "link"),
    ("conditional", "links"),
    ("all", "bibliography"),
    ("filter", "bibliography"),
    ("highlight", "legacy-highlight"),
]


def annotate(text, items):
    tags = iter(items)

    def replace(match):
        spec = next(tags)
        if spec is None:
            return match[0]
        name, kind = spec
        opts = ""
        if name in ("first", "author", "highlight"):
            opts += "output: false, "
        return f'#manual.example(zebraw, "{name}", "{kind}", {opts}'

    result = re.sub(
        r"#zebraw\(lang: false,\s*(?=raw\(example-raw|```typ\s)", replace, text
    )
    assert not list(tags), "Missing example in tagged manual"
    return result


if __name__ == "__main__":
    source = Path(sys.argv[1])
    source.write_text(annotate(source.read_text(), examples))
