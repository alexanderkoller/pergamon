#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography, preprocess-reference
#import "/tests/helpers.typ": reference-metadata
#add-bib-resource("@manual{x,author={Jane Doe},editor={Tim Roe},title={Title},shorttitle={Short},date={2020},label={L},shorthand={S}}")
#context {
  let raw = bibliography.get().x
  let a = preprocess-reference(raw, ("author",))
  let b = preprocess-reference(raw, ("editor",), labeltitle-fields: ("title",))
  assert.eq(a.derived.labelname.source, "author")
  assert.eq(b.derived.labelname.source, "editor")
  assert.eq(a.derived.labeltitle.value, "Short")
  assert.eq(b.derived.labeltitle.value, "Title")
  for ref in (a, b) {
    assert.eq(ref.fields, raw.fields)
    assert.eq(ref.style, (:))
    assert("parsed_names" not in ref and "parsed_dates" not in ref)
    assert.eq(ref.parsed.date.start.year, 2020)
  }
}
#let private-data = (payload: (names: ("Doe",), count: 42))
#let citation = format-citation-authoryear() + (label-generator: (i, r) => (private-data, "custom"))
#refsection(style: (citation-style: citation, reference-style: format-reference()))[
  #print-bibliography(show-all: true, sorting: "nyt")
]
#context {
  let ref = reference-metadata().first().reference
  assert.eq(ref.style, private-data)
  assert.eq(ref.derived.label_key, "custom")
  assert.eq(ref.fields.label, "L")
  assert.eq(ref.fields.shorthand, "S")
}
