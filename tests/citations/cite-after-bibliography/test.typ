// Test for citation after bibliography (tracl #21 / pergamon #139)
#import "/lib.typ": *

#let bib = ```
@misc{test_entry2,
      title={Doesnt matter 2.},
      author={Santa Claus},
      year={2025}
}
```.text


#add-bib-resource(bib)

#refsection(style: numeric-style())[
  #print-bibliography()

  Citation after bibliography: #cite("test_entry2")
]
