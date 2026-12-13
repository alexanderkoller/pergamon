// Switch from a manual alphabetic bundle to a built-in numeric bundle.
// First refsection should show alphabetic labels [Doe24].
// Second refsection should show numeric labels [1].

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

= Legacy alphabetic
#let fcite = format-citation-alphabetic()
#let fref = format-reference()

#refsection(style: (citation-style: fcite, reference-style: fref))[
  Article: #cite("doe2024")

  #print-bibliography()
]

= Style bundle numeric
#refsection(style: numeric-style())[
  Article: #cite("doe2024")

  #print-bibliography()
]
