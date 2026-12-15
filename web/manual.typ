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

/// Mark the chapter that the website splits into individual API pages.
/// The paged manual keeps the chapter in the document flow.
/// -> content
#let api(
  /// The full reference chapter, including its heading.
  body,
) = context {
  if target() == "html" {
    html.elem("div", attrs: (id: "api-chapter"), body)
  } else { body }
}

/// Render Tidy documentation for the active export target.
/// -> content
#let reference(doc, ..options) = context {
  let style = if target() == "html" { web-style } else { base }
  tidy.show-module(doc, style: style, ..options)
}

/// Split a runnable program into editor source, visible line ranges and a listing.
/// -> dictionary
#let split-example(
  /// Full source with optional standalone // begin and // end lines.
  source,
) = {
  let lines = ()
  let focus = ()
  let start = none
  for line in source.split("\n") {
    if line.trim() == "// begin" {
      assert(start == none, message: "Nested // begin in example")
      start = lines.len() + 1
    } else if line.trim() == "// end" {
      assert(start != none, message: "Unexpected // end in example")
      assert(start <= lines.len(), message: "Empty example region")
      focus.push((start, lines.len()))
      start = none
    } else {
      lines.push(line)
    }
  }
  assert(start == none, message: "Missing // end in example")
  if focus.len() == 0 { focus.push((1, lines.len())) }
  let excerpt = focus.map(((first, last)) => {
    let region = lines.slice(first - 1, last)
    let content = region.filter(line => line.trim() != "")
    assert(content.len() > 0, message: "Blank example region")
    let indent = calc.min(..content.map(line => line.find(regex("^ *")).len()))
    region.map(line => if line.trim() == "" { "" } else { line.slice(indent) }).join("\n")
  }).join("\n\n")
  (main: lines.join("\n"), focus: focus, excerpt: excerpt)
}

/// Typeset an excerpt and supply the complete program to the browser editor.
/// -> content
#let example(
  /// Paged listing renderer.
  highlighter,
  /// Import path for this edition.
  package,
  /// Default contents of bibliography.bib.
  default-bib,
  /// A complete Typst program in a raw block.
  source,
  /// Optional replacement bibliography, as a string or raw block.
  bib: none,
  /// Display the bibliography instead of the Typst code.
  show-bib: false,
) = context {
  let program = split-example(source.text.replace(
    regex("(?m)^#import \"lib.typ\""), "#import " + repr(package)))
  let data = if bib == none { default-bib } else if type(bib) == str { bib } else { bib.text }
  let listing = if show-bib { raw(data, lang: "bibtex", block: true) } else {
    raw(program.excerpt, lang: "typ", block: true)
  }
  if target() == "html" {
    let spec = (main: program.main, focus: program.focus, bib: data, package: package, showBib: show-bib)
    html.elem("div", attrs: (class: "example", data-program: json.encode(spec)), listing)
  } else { highlighter(listing, lang: false) }
}
