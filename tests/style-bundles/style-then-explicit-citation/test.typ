// Reuse the reference style when replacing the citation style.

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

= First refsection (numeric bundle)
#let base = numeric-style()
#refsection(style: base)[
  Two articles: #cite("doe2024", "smith2023")

  #print-bibliography()
]

= Second refsection (explicit compact citation, inherited bundle ref style)
#let fcite-compact = format-citation-numeric(compact: true)

#refsection(style: base + (citation-style: fcite-compact))[
  Two articles: #cite("doe2024", "smith2023")

  #print-bibliography()
]
