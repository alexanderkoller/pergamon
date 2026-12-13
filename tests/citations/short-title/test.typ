#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare
#add-bib-resource("@manual{ai,title={AI Handbook},date={2024}}")
#context {
  let alpha = format-citation-alphabetic()
  let ref = prepare(bibliography.get().ai)
  assert.eq((alpha.label-generator)(0, ref).first().label, "AI24")
}

#add-bib-resource(```
@manual{accent,title={École primaire}}
@manual{mixed,title={東京 Guide}}
@manual{greek,title={«Αθήνα»}}
```.text)
#context {
  let alpha = format-citation-alphabetic()
  for (key, expected) in (("accent", "Éco"), ("mixed", "東京"), ("greek", "Αθή")) {
    let ref = prepare(bibliography.get().at(key))
    assert.eq((alpha.label-generator)(0, ref).first().label, expected)
  }
}
