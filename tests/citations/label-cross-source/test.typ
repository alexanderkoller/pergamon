// #193: Different label sources can still produce the same citation.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography, construct-sorting
#import "/tests/helpers.typ": prepare, labeled, citation
#add-bib-resource(```
@manual{a, author={Jane Doe}, title={Zulu}, date={2020}}
@manual{b, label={Doe}, title={Beta}, date={2020}}
@manual{c, title={Doe}, date={2020}}
@manual{d, shortauthor={Doe}, author={John Roe}, title={Delta}, date={2020}}
@manual{e, author={Ann Fox}, label={Doe}, title={Echo}, date={2020}}
```.text)
#context {
  let raw = bibliography.get().values().map(prepare)
  let ay = format-citation-authoryear()
  let alpha = format-citation-alphabetic()
  let order = construct-sorting("t")
  for input in (raw, raw.rev()) {
    let refs = labeled(ay, input, sort: order)
    assert.eq(refs.map(r => r.entry_key), ("b","d","c","e","a"))
    assert.eq(refs.map(r => citation(ay, (r,), "n")),
      ("Doe 2020a","Doe 2020b","Doe 2020c","Fox 2020","Doe 2020d"))
    let letters = labeled(alpha, input, sort: order)
    assert.eq(citation(alpha, letters, "n"), "Doe20a, Doe20b, Doe20c, Doe20d, Doe20e")
    assert.eq(letters.enumerate().map(((i,r)) => content-to-string((alpha.reference-label)(i,r))),
      ("[Doe20a]","[Doe20b]","[Doe20c]","[Doe20d]","[Doe20e]"))
  }
}
