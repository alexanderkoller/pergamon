"""Check the layout budget separately from Tytanic with Typst 0.15.0."""

import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parents[2]
FIXTURE = Path(__file__).with_name("layout-passes.typ").resolve()


def count_layouts(style, mode, output):
    trace = output / "trace.json"
    subprocess.run(
        [
            "typst", "compile", "--root", ROOT,
            "--input", f"style={style}", "--input", f"mode={mode}",
            "--timings", trace, FIXTURE, output / "output.pdf",
        ],
        check=True,
    )
    return sum(
        event["name"] == "layout document" and event["ph"] == "B"
        for event in json.loads(trace.read_bytes())
    )


if __name__ == "__main__":
    # Grid baseline. Accept improvements, but fail if the trace format changes.
    budgets = {"all": 3, "forward": 4}
    failed = False
    with TemporaryDirectory() as directory:
        for style in ("numeric", "alphabetic", "authoryear"):
            for mode, limit in budgets.items():
                passes = count_layouts(style, mode, Path(directory))
                print(f"{style} {mode}: {passes} document layouts (limit {limit})")
                if not 0 < passes <= limit:
                    failed = True
    if failed:
        raise SystemExit("Layout budget exceeded or no document layout events found")
