#import "@preview/tidy:0.4.3"

/// Render a manual listing using native HTML code or the PDF highlighter.
/// -> content
#let listing(highlighter, source, lang: false) = context {
  if target() == "html" { source } else { highlighter(source, lang: lang) }
}

/// Preserve Typst's paged layout inside the web edition's example figures.
/// -> content
#let preview(body, stroke: 1pt, inset: 6pt) = context {
  if target() == "html" {
    for (class, width) in (("wide", 440pt), ("narrow", 240pt)) {
      html.elem("div", attrs: (class: "preview-" + class),
        html.frame(block(width: width, inset: 3pt, body)))
    }
  } else { box(stroke: stroke, inset: inset, body) }
}

// The default variable style uses a stack, which drops its link target in HTML.
#let base = tidy.styles.default
#let web-style = (
  show-outline: base.show-outline,
  show-type: base.show-type,
  show-parameter-list: (fn, style-args: (:)) => html.elem("div", attrs: (class: "signature"), {
    raw(fn.name + "(")
    for (i, (name, info)) in fn.args.pairs().enumerate() {
      if i > 0 { [, ] }
      let arg = raw(name)
      if info.at("description", default: "") != "" {
        link(label(style-args.label-prefix + fn.name + "." + name.trim(".")), arg)
      } else { arg }
      if "types" in info { [: #info.types.join(" | ")] }
    }
    raw(")")
    if fn.at("return-types", default: none) != none { [ → #fn.return-types.join(" | ")] }
  }),
  show-parameter-block: (name, types, body, args, function-name: none, show-default: false, default: none) => html.elem("div", attrs: (class: "parameter"), [
    #heading(name, level: 5)
    #label(function-name + "." + name.trim("."))
    #if types.len() > 0 { raw(types.join(" | ")) }
    #parbreak()
    #body
    #if show-default [#parbreak() Default: #raw(default, lang: "typc")]
  ]),
  show-reference: base.show-reference,
  show-example: base.show-example,
  show-function: (fn, args) => html.elem("section", attrs: (class: "function"), base.show-function(fn, args)),
  show-variable: (item, args) => html.elem("section", attrs: (class: "variable"), [
    #heading(item.name, level: args.first-heading-level + 1)
    #label(args.label-prefix + item.name)
    #if "type" in item { raw(item.type) }
    #eval(item.description, mode: "markup", scope: args.scope)
  ]),
)

/// Render Tidy documentation for the active export target.
/// -> content
#let reference(doc, ..options) = context {
  let style = if target() == "html" { web-style } else { base }
  tidy.show-module(doc, style: style, ..options)
}

/// Mark a manual listing as runnable. The PDF keeps the normal highlighter.
/// The web build assembles and compiles the document for each context.
/// -> content
#let example(
  /// Paged listing renderer.
  highlighter,
  /// Stable example identifier.
  id,
  /// Document context for the editable fragment.
  kind,
  /// Raw Typst or BibTeX listing.
  source,
  /// Optional BibTeX string used instead of the context's sample data.
  bib: none,
  /// Whether to include a separate static output disclosure.
  output: true,
) = context {
  if target() == "html" {
    let attrs = (
      class: "example",
      id: "try-" + id,
      data-example: id,
      data-kind: kind,
      data-source: json.encode(source.text),
    )
    if bib != none { attrs.insert("data-bib", json.encode(bib)) }
    html.elem("div", attrs: attrs, {
      source
      if output {
        html.elem("details", attrs: (class: "static-result"), {
          html.elem("summary", [Show output])
          html.elem("picture", {
            html.elem("source", attrs: (media: "(max-width: 600px)", srcset: "examples/" + id + "-narrow.svg"))
            html.elem("img", attrs: (loading: "lazy", src: "examples/" + id + ".svg", alt: "Output of " + id))
          })
        })
      }
    })
  } else { highlighter(source, lang: false) }
}
