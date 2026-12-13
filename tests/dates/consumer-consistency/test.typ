#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography, construct-sorting
#import "/tests/helpers.typ": prepare, render

#let cases = (
  ("2024", "2024", 2024), ("2024-03-14", "14 March 2024", 2024),
  ("2020/2024", "2020–2024", 2020), ("2020/..", "after 2020", 2020),
  ("../2024", "before 2024", 2024), ("2024?", "2024?", 2024),
  ("2024~", "ca. 2024", 2024), ("-0031", "32 BCE", -31),
  ("0000", "1 BCE", 0), ("0009", "9", 9),
)
#for (i, (date, ..rest)) in cases.enumerate() {
  add-bib-resource("@manual{k" + str(i) + ", author={Jane Doe}, title={Work}, date={" + date + "}}")
}
#add-bib-resource("@manual{legacy, author={Jane Doe}, title={Work}, year={2024}} @manual{missing, title={Work}}")
#context {
  let refs = bibliography.get()
  let ay = format-citation-authoryear(bibstring-style: "long")
  let alpha = format-citation-alphabetic()
  let sort-year = construct-sorting("y")
  let sort-date = construct-sorting("d")
  let descending-year = construct-sorting("yd")
  for (i, (input, expected, year)) in cases.enumerate() {
    let ref = prepare(refs.at("k" + str(i)))
    assert.eq((ay.label-generator)(0, ref).first().label_date, expected, message: input)
    assert(lower(content-to-string(render(ref))).contains(lower(expected)), message: input)
    // Labels can use the end year. Sorting only uses the start.
    let start-year = if input == "../2024" { 0 } else { year }
    assert.eq(sort-year(ref), (start-year,), message: input)
    assert.eq(descending-year(ref), (-start-year,), message: input)
    assert.eq(sort-date(ref).first().first(), start-year, message: input)
    if year >= 1000 {
      assert.eq((alpha.label-generator)(0, ref).first().label, "Doe" + str(year).slice(-2))
    }
  }
  let legacy = prepare(refs.legacy)
  let current = prepare(refs.k0)
  assert.eq(render(legacy), render(current))
  assert.eq(sort-date(legacy), sort-date(current))
  let missing = prepare(refs.missing)
  assert.eq(sort-year(missing), (0,))
  assert.eq((ay.label-generator)(0, missing).first().label_date, "no date")
  let full = prepare(refs.k1)
  assert.eq(render(full, suppress-fields: ("month",)), render(current))
  assert.ne(sort-date(full), sort-date(current))
  let distinct = (refs.k0, refs.k1, refs.k2, refs.k7, refs.k9).map(prepare)
  assert.eq(distinct.sorted(key: sort-date).rev(), distinct.sorted(key: construct-sorting("dd")))
  let hook = (d, ..rest) => "YEAR" + str(d.start.year)
  let custom = format-citation-authoryear(format-date: hook)
  assert.eq((custom.label-generator)(0, full).first().label_date, "YEAR2024")
  assert(content-to-string(render(full, format-date: hook)).contains("YEAR2024"))
}
