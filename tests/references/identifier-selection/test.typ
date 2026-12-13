// #191: Suppression must apply to identifier selection and title links.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, render
#import "../fixtures.typ": entries

#add-bib-resource(entries)
#context {
  let ref = prepare(bibliography.get().manual)
  let ids = ("doi", "url", "eprint")
  let targets = ("https://doi.org/10.1234/abc", "https://example.org", "https://arxiv.org/abs/1234.56789")
  let failures = ()
  for (hidden, expected) in (((), 0), (("url",), 0), (("doi",), 1), (("doi", "url"), 2), (ids, none)) {
    for linked in (true, false) {
      let row = render(ref, print-identifiers: ids, print-eprint: false, link-titles: linked,
        suppress-fields: hidden,
        format-title: (r, title, opts) => "TARGET" + if title.func() == link { title.dest } else { "plain" },
        format-fields: ids.fold((:), (acc, id) => acc + ((id): (d, v, r, f, ..args) => "PRINT" + upper(f))),
      )
      let s = content-to-string(row)
      let printed = ids.filter(id => s.contains("PRINT" + upper(id)))
      let target = if linked and expected != none { targets.at(expected) } else { "plain" }
      let wanted = if expected == none { () } else { (ids.at(expected),) }
      if printed != wanted or not s.contains("TARGET" + target) {
        failures.push((hidden, linked, printed, s.split("TARGET").last().split(". Addendum").first()))
      }
    }
  }
  let extra = content-to-string(render(ref, print-identifiers: ("url", "doi"), print-eprint: true))
  assert(extra.contains("https://example.org") and extra.contains("1234.56789"))
  assert(not extra.contains("10.1234/abc"))
  assert.eq(failures, ())
}
