#import "/lib.typ": *
#add-bib-resource("@manual{dup,title={First}} @manual{dup,title={Last}}")
#refsection(style: numeric-style())[#print-bibliography(show-all: true)]
