#import "/lib.typ": *
#add-bib-resource("@manual{x,title={Example}}")
#let scenario = sys.inputs.case
#let generate(start, refs) = {
  let data = if scenario == "data" { "wrong" } else { (:) }
  let key = if scenario == "key" { 1 } else { "x" }
  let labels = if scenario == "count" { () } else { ((data, key),) }
  (labels, if scenario == "advance" { "wrong" } else { start + 1 })
}
#let citation = format-citation-numeric()
#if scenario in ("data", "key", "count", "advance") {
  citation.insert("global-label-generator", generate)
}
#if scenario == "conflict" {
  citation.insert("label-generator", (i, ref) => ((:), "x"))
}
#if scenario == "missing" {
  let _ = citation.remove("global-label-generator")
}
#if scenario == "marker" {
  citation.insert("reference-label", (i, ref) => ([X],))
}
#let describe = if scenario == "body" { ref => ([legacy],) } else { format-reference() }
#refsection(style: (citation-style: citation, reference-style: describe))[
  #print-bibliography(show-all: true)
]
