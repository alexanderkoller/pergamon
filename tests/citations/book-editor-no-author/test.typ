// Test for book with editor instead of author (#88)
#import "/lib.typ": *

#let bib = ```
@book{Dorfles1969,
  editor    = {Dorfles, Gillo},
  title     = {Kitsch: The World of Bad Taste},
  publisher = {Universe Books},
  address   = {New York},
  year      = {1969}
}
```.text


#add-bib-resource(bib)

#refsection(style: numeric-style())[
  Book with editor, no author: #cite("Dorfles1969")

  #print-bibliography()
]
