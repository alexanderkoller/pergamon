// A manually assembled bundle behaves like the built-in constructor.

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
```.text

#add-bib-resource(bib)

#let fcite = format-citation-numeric()
#let fref = format-reference()

#refsection(style: (citation-style: fcite, reference-style: fref))[
  Article: #cite("doe2024")

  #print-bibliography()
]
