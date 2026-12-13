// #194: The leading credit consumes the full name even when citations
// use a short name. The same person should not be credited again.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, render

#add-bib-resource(```
@manual{a, author={Jane Doe}, title={Manual}}
@manual{b, author={Jane Doe}, shortauthor={JD}, title={Manual}}
@manual{c, editor={Tim Roe}, title={Manual}}
@manual{d, editor={Tim Roe}, shorteditor={TR}, title={Manual}}
```.text)

#context {
  let raw = bibliography.get()
  let short = (raw.b, raw.d).map(prepare)
  assert.eq(short.map(r => r.derived.labelname.source), ("shortauthor", "shorteditor"))
  let credits = r => content-to-string(render(r))
  assert.eq(short.map(credits), (raw.a, raw.c).map(prepare).map(credits))
}
