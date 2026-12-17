#import "@preview/tidy:0.4.3"
#let schema = (:)
#for file in ("citation-styles", "reference-styles") {
  // The builder uses plain descriptions, without the manual's review markup.
  let source = read("/src/" + file + ".typ").replace(
    regex("(?m)^[ \\t]*/// (#llm-content\\[|\\] // llm-content)\\r?\\n"), "")
  let docs = tidy.parse-module(source)
  for fn in docs.functions {
    if fn.name == "format-reference" or fn.name.starts-with("format-citation-") {
      // Help popovers only use the opening paragraph. Keep runnable examples out of the schema.
      let params = fn.args
      for (key, arg) in fn.args {
        if "description" in arg {
          params.at(key).description = arg.description.split(regex("\\n\\s*\\n")).first()
        }
      }
      schema.insert(fn.name, params)
    }
  }
}
// Tapa keeps these assets with the edition that defines the available settings.
#let edition = sys.inputs.at("edition", default: "dev")
#asset("builder/schema.json", bytes(json.encode((
  functions: schema, dev: edition == "dev", version: edition,
  preview: read("preview.typ"), sample: read("sample.bib"),
))))
#let repository = toml("../../typst.toml").package.repository
#asset("builder/index.html", bytes(read("index.html").replace("$repository", repository)))
#for file in ("style.css", "controls.js", "app.js") {
  asset("builder/" + file, read(file, encoding: none))
}
