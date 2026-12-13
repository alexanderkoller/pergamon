// No assertion queries here. They can change the number of layout passes.
#import "/lib.typ": *
#set page(width: 350pt, height: 240pt, columns: 2, margin: 12pt)
#let style = (numeric: numeric-style, alphabetic: alphabetic-style, authoryear: authoryear-style).at(sys.inputs.style)
#let keys = range(24).map(i => "entry" + str(i))
#add-bib-resource(keys.enumerate().map(((i, key)) =>
  "@book{" + key + ",author={Alex Smith},title={Book " + str(i) + "},year={2020}}"
).join("\n"))
#refsection(style: style())[
  #if sys.inputs.mode == "forward" { cite(..keys) }
  #print-bibliography(show-all: sys.inputs.mode == "all")
]
