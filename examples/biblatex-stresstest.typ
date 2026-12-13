#import "../lib.typ": *

#show link: set text(fill: blue)
#set par(justify: true)
#set heading(numbering: "1.1")

#show heading.where(level: 1): it => block(
  below: 1em,
  it
)

#let sorting = "nyt"
#add-bib-resource(read("../bibs/biblatex-examples.bib"))


#let stresstest(citation-style, style-name, bibstring-style: "long") = {
  let fref = format-reference(
    print-date-after-authors: true,
    print-isbn: true,
    print-url: true,
    print-doi: true,
    bibstring-style: bibstring-style
  )

  refsection(style: (citation-style: citation-style, reference-style: fref))[
    = #style-name

    Here we're typesetting the stress-test examples with the #style-name reference style.

    #print-bibliography(
      title: none,
      sorting: sorting,
      show-all: true,
    )
  ]

  pagebreak(weak: true)
}


#stresstest(format-citation-authoryear(), "Author-Year")
#stresstest(format-citation-alphabetic(), "Alphabetic")
#stresstest(format-citation-numeric(), "Numeric")
#stresstest(format-citation-authoryear(), "Author-Year (short bibstrings)", bibstring-style: "short")