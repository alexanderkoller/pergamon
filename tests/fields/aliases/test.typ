#import "/src/bib-util.typ": fd, field-aliases
#import "/src/printfield.typ": printfield
#import "/lib.typ": add-bib-resource
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, render

#for (field, alias) in field-aliases {
  let canonical = (fields: ((field): "canonical"))
  let legacy = (fields: ((alias): "legacy"))
  let both = (fields: canonical.fields + legacy.fields)
  let opts = (eval-mode: none, field-formatters: (:))
  let custom = opts + (field-formatters: ((field): (v, r, f, ..rest) => f + "/" + v))
  for (ref, expected) in ((canonical, "canonical"), (legacy, "legacy"), (both, "canonical")) {
    assert.eq(fd(ref, field, opts), expected)
    assert.eq(printfield(ref, field, opts), expected)
    assert.eq(printfield(ref, field, custom), field + "/" + expected)
    assert.eq(printfield(ref, field, custom + (suppressed-fields: (field,))), none)
  }
}

#add-bib-resource(```
@article{a, author={Jane Doe}, title={A}, journal={Journal}}
@article{b, author={Jane Doe}, title={A}, journaltitle={Journal}}
@thesis{c, author={Jane Doe}, title={T}, type={phdthesis}, school={Uni}, address={Paris}}
@thesis{d, author={Jane Doe}, title={T}, type={phdthesis}, institution={Uni}, location={Paris}}
@manual{e, title={M}, eprint={1234.56789}, archiveprefix={arXiv}}
@manual{f, title={M}, eprint={1234.56789}, eprinttype={arXiv}}
```.text)
#context {
  let refs = bibliography.get()
  for (a, b) in (("a","b"), ("c","d"), ("e","f")) {
    assert.eq(render(prepare(refs.at(a))), render(prepare(refs.at(b))))
  }
}
