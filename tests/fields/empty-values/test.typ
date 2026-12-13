#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare

#add-bib-resource(```
@manual{m,
  title={ Guide }, volume={0}, author={}, shorteditor={   }, editor={Jane Doe},
  publisher={ }, note="", doi={}, pages={}, custom={   }
}
```.text)

#context {
  let entry = bibliography.get().m
  for field in ("author", "shorteditor", "publisher", "note", "doi", "pages", "custom") {
    assert(field not in entry.fields, message: field)
  }
  assert.eq(entry.fields.title, "Guide")
  assert.eq(entry.fields.volume, "0")
  assert.eq(entry.parsed_names.keys(), ("editor",))
  assert.eq(prepare(entry).derived.labelname.source, "editor")
}
