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
#metadata(schema) <schema>
