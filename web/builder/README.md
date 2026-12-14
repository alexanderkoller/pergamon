# Style builder

From the repository root, install the browser dependencies with
`npm ci --prefix web` and run `./web/build.sh`. The manual build
populates the Typst package cache before the builder runs. Use Python 3.11+
and the same Typst and Citegeist setup as the manual.

Serve the built site with
`python3 -m http.server 8794 --bind 127.0.0.1 --directory web/dist`.
Visit [the release builder](http://127.0.0.1:8794/builder/) or
[the development builder](http://127.0.0.1:8794/dev/builder/).
Opening the page directly from disk will prevent the worker from loading.

## How the editions work

The manual and builder use the same release snapshots and development tree.
Each edition gets its own Tidy schema, source bundle, plugin and licenses.
The compiler, renderer, fonts and UI are shared. The release download imports
the version recorded in the release schema on Typst Universe. The development
download imports /lib.typ from the checkout. The worker mounts the corresponding
sources at /lib.typ and resolves dependencies from the static bundle.

The default preview uses sample.bib. A custom file stays in the worker and
page memory. For this preview the builder injects eval-mode: none to treat
bibliography fields literally. That override is excluded from the download.
The URL fragment contains only the base style and changed settings.

## Maintaining the controls

schema.typ runs Tidy on both formatter modules at build time. controls.js
groups those parameters, gives them short labels and supplies a finite set
of function presets. A control appears only when its parameter exists.
The controls read types, descriptions and defaults from Tidy. To expose
a new simple parameter, add its name and label to the appropriate group.
For a function or structured value, provide a preset list or a typed encoder.
Shared links carry option names. Only the local preset table supplies code.

## Checks

From web/builder, run `node check-options.mjs` after building both editions.
It compiles generated documents using native Typst. The release import must
be available from Universe or the local package cache.

With the server running, run `node check.mjs` using Chrome and pdftotext.
It compares browser SVG text with native PDF text, exercises the UI and
downloads, and saves local screenshots under dist/. Set BUILDER_URL to
a different local site root ending in a slash if needed.
