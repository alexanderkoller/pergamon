"""Local preview of the assembled site. Nothing here is deployed to Pages."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import os
import subprocess
import sys
import tempfile
import threading
import time
import traceback

web = Path(__file__).resolve().parent
repo = web.parent
modules = {web / "site.py", web / "watch.py", web / "runtime/build.py"}


class Preview(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def log_request(self, code="-", size="-"):
        if code != 200:
            super().log_request(code, size)

    def do_GET(self):
        path = self.path.split("?", 1)[0]
        if path == "/__revision":
            self.send_response(200)
            self.end_headers()
            self.wfile.write(str(self.server.revision).encode())
        elif path == "/dev/pergamon.pdf":
            result = subprocess.run(
                ["typst", "compile", "--input", "edition=dev", repo / "pergamon.typ", "-"],
                stdout=subprocess.PIPE,
            )
            if result.returncode:
                self.send_error(500, "PDF compilation failed. See the watch terminal.")
                return
            self.send_response(200)
            self.send_header("Content-Type", "application/pdf")
            self.end_headers()
            self.wfile.write(result.stdout)
        else:
            super().do_GET()


def inputs():
    # Ignore build outputs, dependencies and temporary example compilations.
    yield from modules
    for pattern in ("pergamon.typ", "lib.typ", "typst.toml", "src/*.typ", "bibs/*.bib"):
        yield from repo.glob(pattern)
    for pattern in (
        "*.css", "*.js", "pages.mjs", "*.svg", "*.typ", "fonts/*", "runtime/*.js",
        "builder/*.js", "builder/*.css", "builder/*.html", "builder/*.typ",
        "builder/*.bib", "examples/*.js", "examples/build.py", "builder/build.py",
    ):
        yield from web.glob(pattern)


def watch(server, dist, build):
    previous = {}
    notices = None
    while True:
        time.sleep(0.2)
        try:
            current = {p: p.stat().st_mtime_ns for p in inputs() if p.is_file()}
        except FileNotFoundError:
            continue  # An editor replaced a file during the scan.
        if current == previous:
            continue
        changed = current.items() ^ previous.items()
        if previous and any(p in modules for p, _ in changed):
            return  # Reload imported Python modules after closing the server.
        previous = current
        try:
            start = time.monotonic()
            if any(p.is_relative_to(web) and p.suffix != ".typ" for p, _ in changed):
                notices = None
            notices = build(dist, preview=True, initial=not server.revision, notices=notices)
            revision = time.time_ns() // 1_000_000
            script = (web / "watch.js").read_text().replace("REVISION", str(revision))
            for path in (dist / "dev").rglob("index.html"):
                document = path.read_text()
                end = "</body>" if "</body>" in document else "</html>"
                path.write_text(document.replace(end, f"<script>{script}</script>{end}"))
            server.revision = revision
            print(f"Preview ready in {time.monotonic() - start:.2f}s at "
                  f"http://127.0.0.1:{server.server_port}/dev/", flush=True)
        except Exception:
            traceback.print_exc()
            print("Preview failed. Save again to retry.", flush=True)


def serve(port, build):
    with tempfile.TemporaryDirectory() as folder:
        dist = Path(folder) / "site"
        handler = partial(Preview, directory=str(dist))
        with ThreadingHTTPServer(("127.0.0.1", port), handler) as server:
            server.revision = 0
            threading.Thread(target=server.serve_forever, daemon=True).start()
            try:
                watch(server, dist, build)
            except KeyboardInterrupt:
                return
            finally:
                server.shutdown()
    print("Build code changed. Restarting preview.", flush=True)
    os.execv(sys.executable, [sys.executable, *sys.orig_argv[1:]])
