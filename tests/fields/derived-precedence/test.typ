// Review thread #9: precedence of derived and raw fields in printfield.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/src/printfield.typ": default-field-formats
#import "/tests/helpers.typ": prepare, labeled
// A custom BibTeX field must not override disambiguation computed by Pergamon.
#add-bib-resource("@manual{a,author={Doe},title={A},date={2020}} @manual{b,author={Doe},title={B},date={2020},extradate={raw}}")
#context {
  let entries = bibliography.get().values().map(prepare)
  let style = format-citation-authoryear()
  let ref = labeled(style, entries).last()
  let printfield = pergamon-dev.printfield
  let opts = (field-formatters: (:), eval-mode: none)
  let defaults = opts + (field-formatters: default-field-formats)
  assert.eq(ref.fields.extradate, "raw")
  assert.eq(ref.derived.extradate, 1)
  assert.eq(printfield(ref, "extradate", opts), 1)
  assert.eq(printfield(ref, "extradate", defaults), "b")
  assert.eq(printfield(ref, "extradate", defaults + (suppressed-fields: ("extradate",))), none)

  // The same entry cited alone needs no suffix, even with a raw extradate.
  let single = labeled(style, (entries.last(),)).first()
  assert.eq(single.fields.extradate, "raw")
  assert.eq(printfield(single, "extradate", defaults), none)

  // Internal sorting data does not reserve a custom BibTeX field name.
  assert.eq(printfield(ref, "sorting", opts), none)
  assert.eq(printfield(ref + (fields: (sorting: "custom")), "sorting", opts), "custom")
}
