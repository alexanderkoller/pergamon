#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, render

#add-bib-resource(```
@book{work, author={Jane Doe}, editor={Tim Roe}, translator={John Smith}, title={Book}}
```.text)

#context {
  let ref = prepare(bibliography.get().work)
  let _ = ref.derived.remove("labelname")
  for field in ("editor", "translator", "author") {
    let omit = ((field): (..args) => none)
    // Isolate secondary credits from the choice of leading name.
    let macros = (author-editor-others-translator-others: (..args) => none)
    let actual = render(ref, format-fields: omit, format-functions: macros)
    let expected = render(ref, suppress-fields: (field,), format-functions: macros)
    assert.eq(actual, expected, message: field)
  }
}
