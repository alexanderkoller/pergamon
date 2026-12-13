// #193: Matching the text of a shorthand alone should not trigger an extradate.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, labeled, citation
#add-bib-resource(```
@manual{s, shorthand={Doe}, date={2020}, title={Handbook}}
@manual{author, author={Jane Doe}, date={2020}, title={Paper}}
@manual{literal, label={Doe}, date={2020}, title={Reference}}
@manual{title, title={Doe}, date={2020}}
@manual{sameauthor, shorthand={XYZ}, author={Jane Doe}, title={Handbook}, date={2020}}
@manual{sametitle, shorthand={XYZ}, title={Doe}, date={2020}}
```.text)
#context {
  let style = format-citation-authoryear(merge-citations: false)
  let raw = bibliography.get()
  let actual = (:)
  for (a, b) in (("s", "author"), ("s", "literal"), ("s", "title"), ("sameauthor", "author"), ("sametitle", "title")) {
    let refs = labeled(style, (raw.at(a), raw.at(b)).map(prepare))
    actual.insert(a + "-" + b, citation(style, refs, "n"))
  }
  // Biber assigns suffixes to works sharing a name or title and year
  // even when a shorthand hides one of the dates in the citation.
  assert.eq(actual, (
    s-author: "Doe; Doe 2020",
    s-literal: "Doe; Doe 2020",
    s-title: "Doe; Doe 2020",
    sameauthor-author: "XYZ; Doe 2020b",
    sametitle-title: "XYZ; Doe 2020b",
  ))
}
