// Blank label fields should fall through to the usual citation or number.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, labeled, citation
#add-bib-resource(```
@manual{blank, shorthand={   }, title={Guide}, date={2020}}
@manual{label, label={}, title={Guide}, date={2020}}
@manual{short, shorttitle={}, title={Guide}, date={2020}}
@manual{control, title={Guide}, date={2020}}
```.text)
#context {
  let raw = bibliography.get()
  let failures = (:)
  for (name, style) in (("ay", format-citation-authoryear()), ("alpha", format-citation-alphabetic()), ("num", format-citation-numeric())) {
    let visible(r) = citation(style, labeled(style, (prepare(r),)), "n")
    let expected = visible(raw.control)
    for key in ("blank", "label", "short") {
      let actual = visible(raw.at(key))
      if actual != expected { failures.insert(name + "/" + key, actual) }
    }
  }
  assert.eq(failures, (:))
}
