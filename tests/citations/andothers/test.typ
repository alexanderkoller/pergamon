#import "/src/bibtypst.typ": add-bib-resource, bibliography, preprocess-reference
#import "/src/citation-styles.typ": format-citation-alphabetic, format-citation-authoryear

// Tests for author lists that explicitly contain "and others".
// Asserted outputs have been checked against Biblatex.

#let bib = ```
@book{one-known,
  author = {Smith, Jane and others},
  title = {One Known Author},
  date = {2025}
}

@book{two-known,
  author = {Smith, Jane and Jones, John and others},
  title = {Two Known Authors},
  date = {2025}
}

@book{three-known,
  author = {Smith, Jane and Jones, John and Brown, Bob and others},
  title = {Three Known Authors},
  date = {2025}
}

@book{four-known,
  author = {Smith, Jane and Jones, John and Brown, Bob and Davis, Dana and others},
  title = {Four Known Authors},
  date = {2025}
}

@book{three-ordinary,
  author = {Smith, Jane and Jones, John and Brown, Bob},
  title = {Three Ordinary Authors},
  date = {2025}
}

@book{four-ordinary,
  author = {Smith, Jane and Jones, John and Brown, Bob and Davis, Dana},
  title = {Four Ordinary Authors},
  date = {2025}
}
```.text

#add-bib-resource(bib)

#context {
  let refs = bibliography.get()
  let ref = key => preprocess-reference(refs.at(key), ("author",))

  let authoryear = format-citation-authoryear()
  assert.eq(
    (left_label: "Smith et al.", label_date: "2025", extradate: none),
    (authoryear.label-generator)(0, ref("one-known")).first(),
  )
  assert.eq(
    (left_label: "Smith, Jones et al.", label_date: "2025", extradate: none),
    (authoryear.label-generator)(0, ref("two-known")).first(),
  )
  assert.eq(
    (left_label: "Smith et al.", label_date: "2025", extradate: none),
    (authoryear.label-generator)(0, ref("three-known")).first(),
  )
  assert.eq(
    (left_label: "Smith et al.", label_date: "2025", extradate: none),
    (authoryear.label-generator)(0, ref("three-ordinary")).first(),
  )

  let authoryear-all-names = format-citation-authoryear(minnames: 99, maxnames: 99)
  assert.eq(
    (left_label: "Smith, Jones et al.", label_date: "2025", extradate: none),
    (authoryear-all-names.label-generator)(0, ref("two-known")).first(),
  )

  let alphabetic = format-citation-alphabetic()
  assert.eq(
    ((label: "Smi+25"), "Smi+25"),
    (alphabetic.label-generator)(0, ref("one-known")),
  )
  assert.eq(
    ((label: "SJ+25"), "SJ+25"),
    (alphabetic.label-generator)(0, ref("two-known")),
  )
  assert.eq(
    ((label: "SJB+25"), "SJB+25"),
    (alphabetic.label-generator)(0, ref("three-known")),
  )
  assert.eq(
    ((label: "SJB+25"), "SJB+25"),
    (alphabetic.label-generator)(0, ref("four-known")),
  )
  assert.eq(
    ((label: "SJB25"), "SJB25"),
    (alphabetic.label-generator)(0, ref("three-ordinary")),
  )
  assert.eq(
    ((label: "SJB+25"), "SJB+25"),
    (alphabetic.label-generator)(0, ref("four-ordinary")),
  )
}
