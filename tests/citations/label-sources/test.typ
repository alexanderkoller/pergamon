#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography, preprocess-reference
#import "/tests/helpers.typ": prepare, labeled, citation, reference-metadata

#add-bib-resource(```
@manual{all, author={Jane Doe}, shortauthor={Team}, editor={Ann Roe}, shorteditor={Board}, translator={Tim Fox}, title={Manual}, shorttitle={Guide}, date={2020}}
@manual{author, author={Jane Doe}, shorteditor={Board}, editor={Ann Roe}, title={Manual}}
@manual{shorteditor, shorteditor={Board}, editor={Ann Roe}, translator={Tim Fox}, title={Manual}}
@manual{editor, editor={Ann Roe}, translator={Tim Fox}, title={Manual}}
@manual{translator, translator={Tim Fox}, title={Manual}}
@manual{explicit, author={Jane Doe}, translator={Tim Fox}, labelnamefield={translator}, title={Manual}, labeltitlefield={titleaddon}, titleaddon={Addendum}}
@manual{missing, author={Jane Doe}, labelnamefield={editor}, title={Manual}, labeltitlefield={unknown}}
@manual{prefix, shortauthor={given=Arnold, prefix=van, family=Gennep, useprefix=true and others}, author={Jane Doe}, title={Manual}, date={2020}}
```.text)

// Exercise the actual defaults of print-bibliography, then switch policies
// for the same records without changing the source bibliography.
#refsection(style: authoryear-style())[
  #print-bibliography(show-all: true)
]
#refsection(style: alphabetic-style())[
  #print-bibliography(show-all: true, labelname-fields: ("editor", "author"), labeltitle-fields: ("title",))
]
#context {
  let rows = reference-metadata()
  let n = bibliography.get().len()
  assert.eq(rows.len(), 2 * n)
  for (key, source, name) in (
    ("all","shortauthor","Team"), ("author","author","Doe"),
    ("shorteditor","shorteditor","Board"), ("editor","editor","Roe"),
    ("translator","translator","Fox"), ("explicit","translator","Fox"),
    ("missing","author","Doe"), ("prefix","shortauthor","van Gennep et al."),
  ) {
    let (a,b) = rows.filter(r => r.key == key).map(r => r.reference)
    assert.eq(a.derived.labelname.source, source, message: key)
    assert.eq(a.derived.labelname.value, a.parsed.at(source))
    assert.eq(a.style.left_label, name, message: key)
    assert.eq(a.fields, b.fields)
    assert.eq(a.derived.sorting.name_key, b.derived.sorting.name_key)
    if key == "explicit" {
      assert.eq(b.derived.labelname.source, "translator")
      assert.eq(b.derived.labeltitle.value, "Addendum")
      assert.eq(b.style.label, "Fox")
    } else if key == "all" {
      assert.eq(b.style.label, "Roe20")
      assert.eq(a.derived.labeltitle.source, "shorttitle")
      assert.eq(b.derived.labeltitle.source, "title")
    } else if key == "translator" {
      assert("labelname" not in b.derived)
      assert.eq(b.style.label, "Man")
    } else if key == "missing" {
      assert.eq(b.derived.labeltitle.source, "title")
    }
  }
  let raw = bibliography.get().all
  let none-selected = preprocess-reference(raw, (), labeltitle-fields: ())
  assert("labelname" not in none-selected.derived and "labeltitle" not in none-selected.derived)
  let ay = format-citation-authoryear()
  assert.eq(citation(ay, labeled(ay, (none-selected,)), "n"), "all 2020")
  let alpha = format-citation-alphabetic()
  assert.eq((alpha.label-generator)(0, prepare(bibliography.get().prefix)).first().label, "vGen+20")
}

// Dates and names share reference.parsed, but a date is never a name list.
#context {
  let raw = bibliography.get().all
  raw.fields.insert("labelnamefield", "date")
  let ref = preprocess-reference(raw, ("origdate", "date", "author"))
  assert.eq(ref.derived.labelname.source, "author")
  assert.eq(ref.derived.labelname.value, ref.parsed.author)
}
