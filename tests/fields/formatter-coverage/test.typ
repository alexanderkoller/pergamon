#import "/lib.typ": add-bib-resource, content-to-string
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, render
#import "/tests/references/fixtures.typ": entries, fields, show-ids

#add-bib-resource(entries)
#context {
  let talk = prepare(bibliography.get().talk)
  let titles = content-to-string(render(talk, subtitlepunct: ":"))
  assert(titles.contains("Collected: Works. Proceedings: Volume"), message: titles)
  talk.fields.insert("volume", "2")
  let numbered = content-to-string(render(talk, subtitlepunct: ":"))
  assert(numbered.contains("Works. Volume 2: Proceedings"), message: numbered)
  let failures = (:)
  for (key, names) in fields {
    let ref = prepare(bibliography.get().at(key))
    for field in names {
      let marker = "MARKER" + upper(field) + "END"
      let hooks = ((field): (default, value, r, name, ..rest) => "MARKER" + upper(name) + "END")
      let row = render(ref, ..show-ids, format-fields: hooks)
      let count = content-to-string(row).split(marker).len() - 1
      if count != 1 { failures.insert(field, count) }
    }
  }
  assert.eq(failures, (:))
}
