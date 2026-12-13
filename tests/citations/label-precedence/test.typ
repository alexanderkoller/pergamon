// The same entry can have different visible labels in all three styles.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, labeled, citation

#add-bib-resource(```
@manual{all, shorthand={KpV}, label={DX}, shortauthor={Team}, author={Jane Doe}, shorttitle={Guide}, title={Manual}, date={2024}}
@manual{named, label={DX}, shortauthor={Team}, author={Jane Doe}, title={Manual}, date={2024}}
@manual{anonymous, label={DX}, shorttitle={Guide}, title={Manual}, date={2024}}
@manual{short, shorttitle={Guide}, title={Manual}, date={2024}}
@manual{full, title={Manual}, date={2024}}
@misc{main, maintitle={Collected Works}, date={2024}}
@misc{keyonly, date={2024}}
@manual{undated, title={Manual}, label={DX}}
@manual{override, title={Manual}, author={Jane Doe}, editor={Tim Roe}, labelnamefield={editor}, label={DX}, date={2024}}
@manual{literal, title={Manual}, shorthand={Ö-7.β}, author={Jane Doe and others}}
```.text)

#context {
  let ay = format-citation-authoryear()
  let alpha = format-citation-alphabetic()
  let num = format-citation-numeric()
  // Label-only inputs exercise the generators independently of driver requirements.
  for (key, author-year, alphabetic, numeric) in (
    ("all", "KpV", "KpV", "KpV"),
    ("named", "Team 2024", "DX24", "1"),
    ("anonymous", "DX 2024", "DX24", "1"),
    ("short", "Guide 2024", "Gui24", "1"),
    ("full", "Manual 2024", "Man24", "1"),
    ("main", "Collected Works 2024", "Col24", "1"),
    ("keyonly", "keyonly 2024", "key24", "1"),
    ("undated", "DX n.d.", "DX", "1"),
    ("override", "Roe 2024", "DX24", "1"),
    ("literal", "Ö-7.β", "Ö-7.β", "Ö-7.β"),
  ) {
    let ref = prepare(bibliography.get().at(key))
    for (style, expected) in ((ay, author-year), (alpha, alphabetic), (num, numeric)) {
      let refs = labeled(style, (ref,))
      let entry = refs.first()
      assert.eq(entry.fields, ref.fields)
      assert.eq(citation(style, refs, "n"), expected, message: key + " expected " + expected)
      let column = (style.reference-label)(0, entry)
      if column != none {
        assert.eq(content-to-string(column), "[" + expected + "]")
        assert.eq(citation(style, refs, "p"), content-to-string(column))
      } else {
        assert.eq(citation(style, refs, "p"), "(" + expected + ")")
      }
    }
    if "shorthand" in ref.fields {
      let refs = labeled(ay, (ref,))
      for form in ("name", "year", "t", "g") {
        assert.eq(citation(ay, refs, form), ref.fields.shorthand)
      }
    }
  }
}
