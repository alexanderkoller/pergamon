// Test for journal subtitles
#import "/lib.typ": *

#let bib = ```
@article{clls,
  Author = {Markus Egg and Alexander Koller and Joachim Niehren},
  Journal = {Journal of Logic, Language, and Information},
  journalsubtitle = {A journal with subtitles},
  Volume = 10,
  Number = 4,
  Pages = {457--485},
  Title = {The Constraint Language for Lambda Structures},
  Year = 2001
}
```.text


#add-bib-resource(bib)

#refsection(style: numeric-style())[
  Citation: #cite("clls")

  #print-bibliography()
]
