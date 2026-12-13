#import "/lib.typ": *

#let bib = ```
@article{known,
  author = {Doe, Jane},
  title = {Known},
  journal = {Journal},
  year = {2024},
}
```.text

#add-bib-resource(bib)
#let fcite = format-citation-authoryear(missing-citation: "error")

#refsection(style: (citation-style: fcite, reference-style: format-reference()))[
  #cite("missing")
]
