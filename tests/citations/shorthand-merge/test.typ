#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, labeled, citation
#add-bib-resource(```
@manual{s, shorthand={Doe}, date={2019}, title={Handbook}}
@manual{author, author={Jane Doe}, date={2020}, title={Paper}}
@manual{literal, label={Doe}, date={2020}, title={Reference}}
@manual{title, title={Doe}, date={2020}}
@manual{later, author={Jane Doe}, date={2021}, title={Later}}
@manual{another, shorthand={Doe}, title={Other}}
```.text)
#context {
  let merged = format-citation-authoryear()
  let separate = format-citation-authoryear(merge-citations: false)
  let raw = bibliography.get()
  for key in ("author", "literal", "title", "another") {
    let refs = labeled(merged, (raw.s, raw.at(key)).map(prepare))
    for form in ("p", "t", "g", "n", "name", "year") {
      for ordered in (refs, refs.rev()) {
        assert.eq(citation(merged, ordered, form), citation(separate, ordered, form), message: key + "/" + form)
      }
    }
  }
  let interrupted = labeled(merged, (raw.author, raw.s, raw.later).map(prepare))
  assert.eq(citation(merged, interrupted, "n"), "Doe 2020; Doe; Doe 2021")
}
