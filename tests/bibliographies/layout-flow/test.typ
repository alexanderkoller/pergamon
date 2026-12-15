// Keep the label with the first line. Allow the body to cross columns and pages.
#import "/lib.typ": *
#set page(width: 350pt, height: 185pt, margin: 12pt, columns: 2)
#set text(size: 10pt)
#set par(justify: true, hanging-indent: 1em, first-line-indent: 1em, leading: 4pt)
#add-bib-resource(range(9).map(i =>
  "@book{k" + str(i) + ",author={Alex Smith},title={A longer title for testing the line breaks in an entry that must wrap across the boundary between two columns or pages},year={2020}}"
).join("\n"))

#refsection(style: numeric-style())[
  #[
    #set par(spacing: 0.6em)
    #print-bibliography(
      title: none, show-all: true, resume-after: 7,
      highlight: (rendered, ref) => if ref.derived.index in (7, 10) { strong(rendered) } else { rendered },
    )
  ]

  After the bibliography.
]
