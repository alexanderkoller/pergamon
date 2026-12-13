#import "/lib.typ": *

#let bib = ```
@article{known,
  author = {Doe, Jane},
  title = {Known},
  journal = {Journal},
  year = {2024},
}
```.text

#add-bib-resource(bib)

#let numeric = format-citation-numeric()
#let alphabetic = format-citation-alphabetic()
#let authoryear = format-citation-authoryear()

#refsection(style: (citation-style: numeric, reference-style: format-reference()))[
  Default numeric placeholder: #cite("missing-numeric")
]

#refsection(style: (citation-style: alphabetic, reference-style: format-reference()))[
  Default alphabetic placeholder: #cite("missing-alphabetic")
]

#refsection(style: (citation-style: authoryear, reference-style: format-reference()))[
  Default authoryear placeholder: #cite("missing-authoryear")
]

#let custom = format-citation-numeric(
  missing-citation: "placeholder",
  missing-citation-placeholder: key => [MISSING #key],
)

#refsection(style: (citation-style: custom, reference-style: format-reference()))[
  Custom placeholder: #cite("missing-custom")
]

#for factory in (format-citation-numeric, format-citation-alphabetic, format-citation-authoryear) {
  let missing = ("x", "y")
  let default = factory()
  let custom = factory(missing-citation-placeholder: key => [MISSING #key])
  let sep = if factory == format-citation-authoryear { "; " } else { ", " }
  assert.eq(content-to-string((default.format-citation)(missing, "n", (:))), "?x?" + sep + "?y?")
  assert.eq(content-to-string((custom.format-citation)(missing, "n", (:))), "MISSING x" + sep + "MISSING y")
  // A known key awaiting layout must not trigger the undefined-key error.
  let strict = factory(missing-citation: "error")
  let pending = ((kind: "pending-citation", key: "known"),)
  assert.eq(content-to-string((strict.format-citation)(pending, "n", (:))), "?known?")
}
