// Test for entries without a date
#import "/lib.typ": *

#let bib = ```
@article{nodate,
  author       = {Hempel, Carl G.},
  title        = {Science and Human Values},
  journal = {Journal of Negative Results},
}
```.text


#add-bib-resource(bib)

#refsection(style: authoryear-style())[
  Citation with no date: #cite("nodate")

  #print-bibliography()
]
