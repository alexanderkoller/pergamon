// Override the citation formatter without replacing the label functions.
#import "/lib.typ": *

#let bib = ```
@article{doe2024,
  author = {Jane Doe},
  title = {A Test Article},
  journal = {Test Journal},
  year = {2024},
  pages = {1--10},
  volume = {1},
  doi = {10.1234/test},
}

@article{smith2023,
  author = {John Smith},
  title = {Another Article},
  journal = {Other Journal},
  year = {2023},
  volume = {2},
}
```.text

#add-bib-resource(bib)

#let fcite = format-citation-numeric(compact: true)

#let base = numeric-style()
#let citation = base.citation-style + (format-citation: fcite.format-citation)
#refsection(style: base + (citation-style: citation))[
  Two articles: #cite("doe2024", "smith2023")

  #print-bibliography()
]
