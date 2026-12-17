#import "@local/tapa:0.1.0" as tapa: api, code, preview
#import "@preview/tidy:0.4.3"

#let pkg = toml("../typst.toml").package
#let edition = sys.inputs.at("edition", default: sys.inputs.at("version", default: pkg.version))
#let development = edition == "dev"
#let version = if development { pkg.version } else { edition }
// Tapa verifies the checkout even before a release reaches Universe.
#let example-import = if development or "tapa-playground" in sys.inputs {
  "lib.typ"
} else { "@preview/pergamon:" + version }

// The style builder uses the compiler bundled with the interactive examples.
#let interactive = sys.inputs.at("tapa-playground", default: false)
#let introduction = context {
  html.elem("img", attrs: (src: "pergamon-altar.svg", alt: ""))
  html.elem("small", if development { "Unreleased development manual" } else { "Typst package manual · v" + version })
  html.elem("h1")[Pergamon]
  html.elem("p", pkg.description)
  if interactive { html.elem("a", attrs: (href: "builder/"))[Style builder] }
}

/// Apply Pergamon’s branding and include the style builder in interactive editions.
/// -> content
#let layout(body) = context {
  let content = context {
    if target() == "html" {
      show v: none
      show h: none
      show align: it => it.body
      show place: none
      show link: it => {
        let prefix = pkg.repository + "/blob/"
        if not development and type(it.dest) == str and it.dest.starts-with(prefix + "main/") {
          link(it.dest.replace(prefix + "main/", prefix + version + "/"), it.body)
        } else { it }
      }
      body
    } else { body }
  }
  if target() == "bundle" {
    asset("pergamon-altar.svg", read("pergamon-altar.svg", encoding: none))
    if interactive { include "builder/schema.typ" }
    show html.elem.where(tag: "a"): it => {
      if interactive and it.attrs.at("class", default: "") == "pdf-link" {
        let builder = it.attrs.href.trim("manual.pdf", at: end) + "builder/"
        html.elem("a", attrs: (class: "builder-link", href: builder))[Style builder]
      }
      it
    }
    tapa.manual(
      title: "Pergamon",
      introduction: introduction,
      navbar: link(pkg.repository)[GitHub ↗],
      css: read("tapa.css"),
      content,
    )
  } else { content }
}

/// Render a documented module without a separate module outline.
/// -> content
#let reference(scope, source, ..options) = tapa.reference(
  tidy.parse-module(source, scope: scope), show-outline: false, ..options,
)

/// Enable the shared example fences in the guide and Tidy descriptions.
/// -> content
#let examples(bib, collection, body, article: "") = {
  // Cancel the outer fence’s 0.8em scaling before Tapa creates another raw block.
  let listing(name, library: example-import, ..options) = body => {
    show raw.where(lang: name, block: true): set text(size: 1.25em)
    tapa.define-example(name, library: library, preview: false, ..options)(body)
  }
  let sample = ("bibliography.bib": bib)
  let all-entries = ("bibliography.bib": collection)
  let document = ```typ
    #add-bib-resource(read("bibliography.bib"))
    // example
    ```
  show: listing("program-example", library: none, files: sample)
  show: listing("setup-example", files: sample)
  show: listing("document-example", files: sample, template: document)
  show: listing("collection-example", files: all-entries, template: document)
  show: listing("resource-example", files: sample, template: ```typ
    // example
    #refsection(style: authoryear-style())[
      #cite("bender20:_climb_nlu")
      #print-bibliography()
    ]
    ```)
  show: listing("citation-example", files: sample, template: ```typ
    #add-bib-resource(read("bibliography.bib"))
    #refsection(style: authoryear-style())[
      // example
      #print-bibliography()
    ]
    ```)
  show: listing("bibliography-example", files: all-entries, template: ```typ
    #add-bib-resource(read("bibliography.bib"))
    #refsection(style: authoryear-style())[
      // example
    ]
    ```)
  show: listing("cited-example", files: sample, template: ```typ
    #add-bib-resource(read("bibliography.bib"))
    #refsection(style: authoryear-style())[
      #cite("bender20:_climb_nlu")
      // example
    ]
    ```)
  show: listing("numeric-example", files: sample, template: ```typ
    #add-bib-resource(read("bibliography.bib"))
    #refsection(style: numeric-style())[
      #cite("bender20:_climb_nlu")
      // example
    ]
    ```)
  show: listing("indent-example", files: all-entries, template: ```typ
    #add-bib-resource(read("bibliography.bib"))
    #refsection(style: numeric-style())[
      #cite("bender20:_climb_nlu", "atlas", "maps")
      // example
    ]
    ```)
  show: listing("style-example", files: sample, template: ```typ
    #add-bib-resource(read("bibliography.bib"))
    // example
    #refsection(style: style)[
      #citet("bender20:_climb_nlu")
      #print-bibliography()
    ]
    ```)
  show: listing("link-example", files: all-entries, template: ```typ
    #add-bib-resource(read("bibliography.bib"))
    // example
    #refsection(style: authoryear-style())[
      #cite("bender20:_climb_nlu") and #cite("maps")
      #print-bibliography()
    ]
    ```)
  let formatter = ```typ
    #add-bib-resource(read("bibliography.bib"))
    #let custom = (
      // example
    )
    #refsection(style: authoryear-style())[
      #print-bibliography(show-all: true, format-reference: custom)
    ]
    ```
  show: listing("formatter-example", files: sample, template: formatter)
  show: listing("article-example", files: ("bibliography.bib": article), template: formatter)
  show: listing("shorthand-example", lang: "bibtex", file: "bibliography.bib", template: ```typ
    #add-bib-resource(read("bibliography.bib"))
    #refsection(style: numeric-style())[
      #cite("cms")
      #print-bibliography()
    ]
    ```)

  // API examples supply only the argument or expression being explained.
  show: listing("filter-example", files: sample, template: ```typ
    #add-bib-resource(read("bibliography.bib"), source-id: "other.bib")
    #refsection(style: authoryear-style())[
      #print-bibliography(show-all: true,
        // example
      )
    ]
    ```)
  let reference = ```typ
    #add-bib-resource(read("bibliography.bib"))
    #refsection(style: authoryear-style())[
      #print-bibliography(show-all: true, title: none, format-reference: format-reference(
        // example
      ))
    ]
    ```
  show: listing("reference-example", template: reference, files: sample)
  show: listing("url-date-example", template: reference, files: ("bibliography.bib":
    `@online{demo, title={Example}, url={https://example.org}, urldate={2024-03-14}}`))
  show: listing("name-example", template: ```typ
    #{
      let name-parts = (given: "Emily M.", family: "Bender")
      // example
    }
    ```)
  show: listing("date-example", template: ```typ
    #{
      let options = (suppressed-fields: (), bibstring: (march: "March", nodate: "n.d."))
      // example
    }
    ```)
  show: listing("date-range-example", template: ```typ
    #{
      let options = (suppressed-fields: ())
      let reference = (parsed: (date: (
        kind: "between", start: (year: 1991), end: (year: 2018),
        approximate: false, uncertain: false,
      )))
      // example
    }
    ```)
  body
}
