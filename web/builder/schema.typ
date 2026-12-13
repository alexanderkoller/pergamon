#import "@preview/tidy:0.4.3"
#let schema = (:)
#for file in ("citation-styles", "reference-styles") {
  let docs = tidy.parse-module(read("/src/" + file + ".typ"))
  for fn in docs.functions {
    if fn.name == "format-reference" or fn.name.starts-with("format-citation-") {
      schema.insert(fn.name, fn.args)
    }
  }
}
#metadata(schema) <schema>
