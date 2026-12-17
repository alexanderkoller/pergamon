#import "/src/bibtypst.typ": add-bib-resource, bibliography, cite, preprocess-reference, print-bibliography, refsection
#import "/src/bibstrings.typ": default-long-bibstring
#import "/src/citation-styles.typ": format-citation-alphabetic, format-citation-authoryear
#import "/src/names.typ": family-names, format-name, labelalpha-name, parse-name-format
#import "/src/printfield.typ": print-name
#import "/src/reference-styles.typ": format-reference


#let fallback = parse-name-format((:))
#let doe = (family: "Doe", given: "Jane")
#assert.eq(format-name(doe, "author", parse-name-format("Dr. {given} {family}")), "Dr. Jane Doe")
#assert.eq(format-name(doe, "author", parse-name-format("({family})")), "(Doe)")
#assert.eq(format-name((:), "author", parse-name-format("({family})")), "()")
#assert.eq(format-name(doe, "author", parse-name-format("({prefix} {family})")), "(Doe)")

#assert.eq(
  "Arnold van Gennep",
  format-name((given: "Arnold", prefix: "van", family: "Gennep", suffix: ""), "author", fallback),
)

#assert.eq(
  "Doe",
  format-name((given: "", prefix: "", family: "Doe", suffix: ""), "author", fallback),
)

#assert.eq(
  "JPS d Rousse",
  format-name(
    (
      given: "Jean Pierre Simon",
      prefix: "de la",
      family: "Rousse",
      suffix: "",
      given-initials: "JPS",
      prefix-initials: "d",
    ),
    "author",
    parse-name-format("{g} {p} {family}"),
  ),
)

#assert.eq(
  "Jean Pierre Simon de la Rousse",
  format-name(
    (
      given: "Jean Pierre Simon",
      prefix: "de la",
      family: "Rousse",
      suffix: "",
      given-initials: "JPS",
      prefix-initials: "d",
    ),
    "author",
    parse-name-format("{given} {prefix} {family} {suffix}"),
  ),
)

#let parsed-name-format = parse-name-format((
  author: "{family}, {given}",
  editor: "{given} {family}",
))

#assert.eq(
  "Gennep, Arnold",
  format-name(
    (given: "Arnold", prefix: "van", family: "Gennep", suffix: ""),
    "author",
    parsed-name-format,
  ),
)

#assert.eq(
  ("Gennep", "van Gennep"),
  family-names((
    (given: "Arnold", prefix: "van", family: "Gennep", suffix: ""),
    (given: "Arnold", prefix: "van", family: "Gennep", suffix: "", use-prefix: true),
  )),
)

#assert.eq(
  "Sau",
  labelalpha-name((given: "Ferdinand", prefix: "de", family: "Saussure", suffix: ""), family-width: 3),
)

#assert.eq(
  "dSau",
  labelalpha-name((given: "Ferdinand", prefix: "de", family: "Saussure", suffix: "", use-prefix: true), family-width: 3),
)

#let print-options = (
  name-format: parse-name-format("{given} {prefix} {family} {suffix}"),
  bibstring: default-long-bibstring,
  list-middle-delim: ", ",
  list-end-delim-two: " and ",
  list-end-delim-many: ", and ",
  minnames: 9999,
  maxnames: 9999,
)

#assert.eq(
  "Maximilian Linhoff et al.",
  print-name((
    (given: "Maximilian", prefix: "", family: "Linhoff", suffix: ""),
    (given: "", prefix: "", family: "others", suffix: ""),
  ), "author", print-options),
)

#let bib = ```
@book{sort-a,
  author = {given=Arnold, prefix=van, family=Gennep},
  title = {A},
  year = {2020},
}

@book{sort-b,
  author = {given=Arnold, prefix=van, family=Gennep, useprefix=true},
  title = {B},
  year = {2020},
}

@book{saussure-no-prefix,
  author = {given=Ferdinand, prefix=de, family=Saussure},
  title = {Course},
  year = {1916},
}

@book{saussure-prefix,
  author = {given=Ferdinand, prefix=de, family=Saussure, useprefix=true},
  title = {Course With Prefix},
  year = {1917},
}

@book{multi-prefix,
  author = {given=Ferdinand, prefix=de, family=Saussure, useprefix=true and given=Noam, family=Chomsky},
  title = {Multi},
  year = {2026},
}
```.text

#add-bib-resource(bib)

#context {
  let bib = bibliography.get()
  let ref-a-default = preprocess-reference(bib.at("sort-a"), ("author",))
  let ref-b-default = preprocess-reference(bib.at("sort-b"), ("author",))
  let ref-a-prefix-sort = preprocess-reference(bib.at("sort-a"), ("author",), use-prefix-in-sorting: true)

  assert("author" in ref-a-default.parsed)
  assert(not "parsed_names" in ref-a-default)
  assert.eq(dictionary, type(ref-a-default.style))
  assert.eq("Gennep,Arnold", ref-a-default.derived.sorting.by_name_field.author)
  assert.eq("Gennep,Arnold", ref-b-default.derived.sorting.by_name_field.author)
  assert.eq("van Gennep,Arnold", ref-a-prefix-sort.derived.sorting.by_name_field.author)
  assert.eq(("Gennep",), family-names(ref-a-default.derived.labelname.value))
  assert.eq(("van Gennep",), family-names(ref-b-default.derived.labelname.value))

  let authoryear = format-citation-authoryear()
  assert.eq((left_label: "Gennep", label_date: "2020", extradate: none), (authoryear.label-generator)(0, ref-a-default).first())
  assert.eq((left_label: "van Gennep", label_date: "2020", extradate: none), (authoryear.label-generator)(0, ref-b-default).first())

  let alphabetic = format-citation-alphabetic()
  let ref-saussure-no-prefix = preprocess-reference(bib.at("saussure-no-prefix"), ("author",))
  let ref-saussure-prefix = preprocess-reference(bib.at("saussure-prefix"), ("author",))
  let ref-multi-prefix = preprocess-reference(bib.at("multi-prefix"), ("author",))
  assert.eq((label: "Sau16"), (alphabetic.label-generator)(0, ref-saussure-no-prefix).first())
  assert.eq((label: "dSau17"), (alphabetic.label-generator)(0, ref-saussure-prefix).first())
  assert.eq((label: "dSC26"), (alphabetic.label-generator)(0, ref-multi-prefix).first())
}

#let fcite = format-citation-authoryear()
#refsection(style: (citation-style: fcite, reference-style: format-reference()))[
  #cite("sort-a", "sort-b")
  #print-bibliography(
    sorting: "n",
    use-prefix-in-sorting: true,
  )
]
