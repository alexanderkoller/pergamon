// Every built-in driver should print the publication date and its suffix once.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, render

#let types = (
  "article", "inproceedings", "incollection", "book", "misc", "thesis",
  "booklet", "collection", "inbook", "manual", "online", "patent",
  "periodical", "proceedings", "report", "unpublished", "dataset",
)
#for kind in types {
  let role = if kind in ("periodical", "proceedings", "collection") { "editor" } else { "author" }
  add-bib-resource("@" + kind + "{" + kind + "," + role + "={Jane Doe},
    title={Work}, date={2024}, booktitle={Book}, journaltitle={Journal},
    volume={1}, number={2}, type={Report}, institution={Institute}, url={https://example.org}}")
}
#context {
  let errors = ()
  for raw in bibliography.get().values() {
    let ref = prepare(raw)
    ref.derived.insert("extradate", 1)
    for early in (false, true) {
      let row = content-to-string(render(ref, print-date-after-authors: early,
        format-date: (date, ..args) => "Y" + str(date.start.year)))
      if (row.matches("Y2024").len() != 1 or not row.contains("Y2024b") or
        (row.position("Y2024b") < row.position("Work")) != early) {
        errors.push((ref.entry_type, early, row))
      }
    }
  }
  assert.eq(errors, ())
}
