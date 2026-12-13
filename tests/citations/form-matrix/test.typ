#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, labeled, citation

#add-bib-resource(```
@manual{a, author={Jane Doe}, title={A}, date={2020}}
@manual{b, author={Jane Doe}, title={B}, date={2021}}
@manual{c, author={John Roe}, title={C}, date={2021}}
@manual{d, author={Jane Doe}, title={D}, date={2020}}
@manual{e, author={Jane Doe}, title={E}}
@manual{f, author={Jane Doe}, title={F}}
@manual{s, shorthand={ABC}, title={S}}
```.text)
#context {
  let merged = format-citation-authoryear()
  let separate = format-citation-authoryear(merge-citations: false)
  let pair(a,b) = labeled(merged, (a,b).map(k => prepare(bibliography.get().at(k))))
  let same = pair("a","b")
  let different = pair("a","c")
  let single = same.slice(0,1)
  let failures = ()
  for (form, one, two, unmerged) in (
    ("p", "(Doe 2020)", "(Doe 2020, 2021)", "(Doe 2020; Doe 2021)"),
    ("t", "Doe (2020)", "Doe (2020, 2021)", "Doe (2020); Doe (2021)"),
    ("g", "Doe's (2020)", "Doe's (2020, 2021)", "Doe's (2020); Doe's (2021)"),
    ("n", "Doe 2020", "Doe 2020, 2021", "Doe 2020; Doe 2021"),
    ("name", "Doe", "Doe", "Doe; Doe"),
    ("year", "2020", "2020, 2021", "2020; 2021"),
  ) {
    for refs in (single, different, pair("a","s"), (same.first(), "missing", same.last())) {
      assert.eq(citation(merged, refs, form), citation(separate, refs, form))
    }
    assert.eq(citation(merged, single, form), one)
    assert.eq(citation(separate, same, form), unmerged)
    let actual = citation(merged, same, form)
    if actual != two { failures.push((form, actual, two)) }
  }
  assert.eq(citation(merged, pair("a","d"), "t"), "Doe (2020a, 2020b)")
  assert.eq(citation(merged, pair("e","f"), "t"), "Doe (n.d.[a], n.d.[b])")
  let affixed = citation(merged, same, "p", prefix: "see", suffix: "p. 7")
  if affixed != "(see Doe 2020, 2021, p. 7)" { failures.push(("affixes", affixed)) }
  let tight = format-citation-authoryear(prefix-separator: "/", suffix-separator: ":")
  assert.eq(citation(tight, single, "n", prefix: "cf", suffix: "7"), "cf/Doe 2020:7")
  assert.eq(failures, ())
}
