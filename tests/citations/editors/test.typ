// Test for editor field in incollection entries
#import "/lib.typ": *

#let bib = ```
@incollection{hempel1965science,
  author       = {Hempel, Carl G.},
  title        = {Science and Human Values},
  booktitle    = {Aspects of Scientific Explanation},
  publisher    = {The Free Press},
  editor = {Carl Gustav Hempel},
  location     = {New York},
  year         = {1965},
  pages        = {81--96},
}
```.text


#add-bib-resource(bib)

#refsection(style: numeric-style())[
  Citation: #cite("hempel1965science")

  #print-bibliography()
]
