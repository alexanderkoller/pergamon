// Fixed-width labels, wrapping, hanging indents and the space around each list.
#import "/lib.typ": *
#set page(width: 255pt, height: auto, margin: 12pt)
#set text(size: 10pt)
#set par(spacing: 0.4em, leading: 0.45em, first-line-indent: 1em, hanging-indent: 1em)
#add-bib-resource(```
@book{a, author={Ada Li}, title={A short introduction to grammar and its applications}, year=2020}
@book{b, author={Bea Anderson}, title={Patterns in language}, year=2021}
@book{c, author={Cora Xu}, title={A handbook of computational linguistics for beginners}, year=2022}
```.text)

#refsection(style: authoryear-style())[
  #cite("a", "b", "c")
  #print-bibliography(title: [Author–year])

  First paragraph after the bibliography.

  Second paragraph after the bibliography.
]

#refsection(style: numeric-style())[
  #cite("a", "b", "c")
  #print-bibliography(title: [Numeric], resume-after: 8)
]

#refsection(style: alphabetic-style())[
  #cite("a", "b", "c")
  #set par(spacing: 0.6em)
  #print-bibliography(title: [Alphabetic], label-sep: 1.4em)
]
