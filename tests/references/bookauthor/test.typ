#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, render

#add-bib-resource(```
@inbook{same, author={Jane Doe}, bookauthor={Doe, Jane}, title={Chapter}, booktitle={Book}}
@inbook{other, author={Jane Doe}, bookauthor={John Smith}, title={Chapter}, booktitle={Book}}
@inbook{absent, author={Jane Doe}, title={Chapter}, booktitle={Book}}
```.text)

#context {
  let entries = bibliography.get()
  let baseline = render(prepare(entries.absent))
  assert.eq(render(prepare(entries.same)), baseline)
  let other = prepare(entries.other)
  assert.eq(render(other, suppress-fields: ("bookauthor",)), baseline)
  assert.eq(content-to-string(render(other)).split("John Smith").len(), 2)
}
