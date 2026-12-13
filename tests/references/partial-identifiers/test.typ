// #191: A suppressed eprint must not leave a link to the service root.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, render
#add-bib-resource("@manual{m,title={Manual},eprinttype={arXiv},eprint={1234.56789}}")
#context {
  let ref = prepare(bibliography.get().m)
  // Suppressing the identifier should also remove its link from the title.
  let hidden = render(ref, suppress-fields: ("eprint",))
  assert.eq(content-to-string(hidden), "Manual.")
  assert.eq(hidden, render(ref, suppress-fields: ("eprint",), link-titles: false))
}
