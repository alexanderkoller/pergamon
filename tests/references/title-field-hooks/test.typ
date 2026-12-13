#import "/lib.typ": *

#let ref = (
  entry_type: "manual",
  entry_key: "example",
  fields: (title: "Original", subtitle: "Subtitle", url: "https://example.org"),
  parsed: (:),
  derived: (:),
)

#for linked in (false, true) {
  let render = format-reference(
    link-titles: linked,
    subtitlepunct: ":",
    format-fields: (
      title: (default, value, ..args) => "*" + upper(value) + "*",
      subtitle: (default, value, ..args) => emph(lower(value)),
    ),
    format-title: (reference, title, options) => {
      assert.eq(title.func() == link, linked)
      assert.eq(content-to-string(title), "ORIGINAL: subtitle")
      title
    },
  )
  let row = render(ref)
  assert(content-to-string(row).contains("ORIGINAL: subtitle"))
}
