// Only the alphabetic style disambiguates duplicate shorthands.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, labeled, citation
#add-bib-resource(```
@manual{a, title={Alpha}, shorthand={ABC}, date={2020}}
@manual{b, title={Beta}, shorthand={ABC}, date={2020}}
@manual{c, title={Gamma}, shorthand={ABC}, date={2021}}
@manual{d, title={Delta}, shorthand={1}}
@manual{e, title={Epsilon}, author={Jane Doe}, date={2020}}
@manual{f, title={Zeta}, shorthand={Doe20}}
@manual{g, title={Eta}, shorthand={Doe 2020}}
@manual{h, title={Theta}, shorthand={J01}}
```.text)
#context {
  let raw = bibliography.get()
  let ay = format-citation-authoryear()
  let num = format-citation-numeric()
  let alpha = format-citation-alphabetic()
  let custom = num + (global-label-generator: num.global-label-generator.with(format-string: "J{:02}"))
  for (scenario, style, a, b, expected) in (
    ("alphabetic duplicates", alpha, "a", "b", ("ABCa", "ABCb")),
    ("alphabetic abbreviation", alpha, "f", "e", ("Doe20a", "Doe20b")),
    ("author-year same date", ay, "a", "b", ("ABC", "ABC")),
    ("author-year different dates", ay, "a", "c", ("ABC", "ABC")),
    ("author-year full label", ay, "g", "e", ("Doe 2020", "Doe 2020")),
    ("numeric duplicates", num, "a", "b", ("ABC", "ABC")),
    ("numeric index", num, "d", "e", ("1", "1")),
    ("formatted index", custom, "h", "e", ("J01", "J01")),
  ) {
    let refs = labeled(style, (raw.at(a),raw.at(b)).map(prepare))
    let labels = refs.map(r => citation(style, (r,), "n"))
    for (i,r) in refs.enumerate() {
      let column = (style.reference-label)(i,r)
      if column != none { assert.eq(content-to-string(column), "[" + labels.at(i) + "]") }
    }
    assert.eq(labels, expected, message: scenario)
  }
}
