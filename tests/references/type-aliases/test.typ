#import "/tests/helpers.typ": render
#import "/lib.typ": content-to-string

#let failures = ()
#for (legacy, modern, extra) in (
  ("conference", "inproceedings", (:)),
  ("electronic", "online", (:)),
  ("www", "online", (:)),
  ("mastersthesis", "thesis", (type: "mathesis")),
  ("phdthesis", "thesis", (type: "phdthesis")),
  ("techreport", "report", (type: "techreport")),
) {
  let fields = (author: "Doe", title: "Work", booktitle: "Proceedings",
    institution: "Uni", url: "https://example.org", note: "MARKER")
  let ref = (entry_type: legacy, entry_key: "k", fields: fields,
    parsed: (author: ((family: "Doe"),)), derived: (labelname: (source: "author")))
  let canonical = ref + (entry_type: modern, fields: fields + extra)
  assert.eq(render(ref), render(canonical), message: legacy)
  let hidden = ((modern): ("note",))
  let expected = render(canonical, suppress-fields: hidden)
  assert(not content-to-string(expected).contains("MARKER"))
  assert.eq(render(ref, suppress-fields: ((legacy): ("note",))), expected)
  let combined = ("*": ("subtitle",), (legacy): ("note",), (modern): ("titleaddon",))
  let annotated = ref + (fields: fields + (subtitle: "Subtitle", titleaddon: "Addon"))
  assert.eq(render(annotated, suppress-fields: combined), expected, message: legacy)
  if render(ref, suppress-fields: hidden) != expected { failures.push(legacy) }
}
#assert.eq(failures, ())
