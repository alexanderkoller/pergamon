// #194: Hiding the author can credit the editor twice.
// #191: Hiding the DOI must also change the title link.
#import "/lib.typ": add-bib-resource, content-to-string
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, render
#import "../fixtures.typ": entries, fields, show-ids

#add-bib-resource(entries)
#context {
  let differences = (:)
  for (key, names) in fields {
    for field in names {
      let entry = bibliography.get().at(key)
      if field in ("title", "journaltitle", "booktitle") { continue }
      // An article number requires a volume in both variants.
      if field == "volume" { let _ = entry.fields.remove("number") }
      let stripped = entry
      let _ = stripped.fields.remove(field)
      for section in ("parsed_names", "parsed_dates") {
        if field in stripped.at(section, default: (:)) {
          let _ = stripped.at(section).remove(field)
        }
      }
      let expected = render(prepare(stripped), ..show-ids)
      let actual = render(prepare(entry), ..show-ids, suppress-fields: (field,))
      if actual != expected {
        differences.insert(field, if content-to-string(actual) == content-to-string(expected) {
          "Same text, different content"
        } else {
          (content-to-string(actual), content-to-string(expected))
        })
      }
    }
  }
  assert.eq(differences, (:))
}
