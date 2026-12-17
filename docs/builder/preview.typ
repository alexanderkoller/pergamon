#import "/lib.typ": *
#import "my-style.typ": my-style
#import "/src/bibtypst.typ": load-bibliography
#set page(width: 364pt, height: auto, margin: 3pt)
#set text(font: "Libertinus Serif", size: 12pt, fill: rgb("#1d3335"))
#set par(leading: 0.6em, spacing: 0.9em)
#show link: set text(fill: rgb("#086760"))
#let custom = read("custom.bib")
#let keys = if custom == "" {
  ("places", "atlas", "maps", "streets")
} else {
  let all = load-bibliography(custom).keys()
  all.slice(0, calc.min(8, all.len()))
}
#assert(keys.len() > 0, message: "No BibTeX entries found.")
#add-bib-resource(if custom == "" { read("sample.bib") } else { custom })
#refsection(style: my-style)[
  = Citations
  #if custom == "" [
    #citet("places") describe how street names preserve local history.

    Maps shape how we remember cities #citep(..keys).

    Local accounts #cite("voices", "routes", prefix: "see", suffix: "p. 12") complement archival records #citep("archive", "index").
  ] else [
    #citet(keys.first())

    #citep(..keys)
  ]
  #v(0.5em)
  #print-bibliography()
]
