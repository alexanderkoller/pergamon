#import "/lib.typ": add-bib-resource, content-to-string
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, render
#import "/tests/references/fixtures.typ": entries, fields, show-ids

#add-bib-resource(entries)
#context {
  for (key, names) in fields {
    let ref = prepare(bibliography.get().at(key))
    let original = render(ref, ..show-ids)
    for field in names {
      let hooks = ((field): (default, ..args) => default(..args))
      assert.eq(render(ref, ..show-ids, format-fields: hooks), original, message: field)
    }
  }
  let ref = prepare(bibliography.get().manual)
  let original-date = render(ref, additional-fields: ("origdate",),
    format-fields: (origdate: (default, value, ..args) => "ORIGINAL" + str(value.start.year)))
  assert(content-to-string(original-date).contains("ORIGINAL1900"))
  let differences = (:)
  for field in ("subtitle", "titleaddon", "editor", "location", "publisher", "urldate") {
    let hidden = render(ref, ..show-ids, suppress-fields: (field,))
    let omitted = render(ref, ..show-ids, format-fields: ((field): (..args) => none))
    if omitted != hidden { differences.insert(field, content-to-string(omitted)) }
    let marked = render(ref, ..show-ids, format-fields: ((field): (..args) => strong[MARKER]))
    let plain = render(ref, ..show-ids, format-fields: ((field): (..args) => "MARKER"))
    assert(content-to-string(marked).contains("MARKER"), message: field)
    assert.eq(content-to-string(marked), content-to-string(plain), message: field)
    assert.ne(marked, plain, message: field)
  }
  assert.eq(differences, (:))
}
