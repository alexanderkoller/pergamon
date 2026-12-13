#import "/src/bibtypst.typ": add-bib-resource, bibliography, preprocess-reference, label-sort-deduplicate
#import "/src/citation-styles.typ": format-citation-authoryear, format-citation-alphabetic, format-citation-numeric
#import "/src/content-to-string.typ": content-to-string

#let bib = ```
@manual{cms,
  title = {The Chicago Manual of Style},
  date = {2003},
  label = {CMS},
  shorttitle = {Chicago Manual of Style}
}

@online{ctan,
  title = {CTAN},
  url = {http://www.ctan.org},
  label = {CTAN}
}

@periodical{jcg,
  title = {Computers and Graphics},
  year = {2011}
}

@book{kant-kpv,
  author = {Kant, Immanuel},
  title = {Kritik der praktischen Vernunft},
  date = {1788},
  shorthand = {KpV}
}

@misc{named-label,
  author = {Doe, Jane},
  title = {Named Explicit Label},
  date = {2024},
  label = {DX}
}

@misc{same-title-a,
  title = {Same Title},
  date = {2020},
  label = {STA}
}

@misc{same-title-b,
  title = {Same Title},
  date = {2020},
  label = {STB}
}

@misc{same-title-title-a,
  title = {Same Title Only},
  date = {2020}
}

@misc{same-title-title-b,
  title = {Same Title Only},
  date = {2020}
}

@misc{numeric-extra,
  title = {Numeric Extra},
  date = {2021}
}

@book{maintitle-only,
  maintitle = {Collected Works}
}

@misc{source-override,
  author = {Author, Alice},
  editor = {Editor, Eve},
  title = {Main Title},
  titleaddon = {Addon Title},
  labelnamefield = {editor},
  labeltitlefield = {titleaddon}
}

```.text

#add-bib-resource(bib)

#context {
  let refs = bibliography.get()
  let ref = key => preprocess-reference(
    refs.at(key),
    ("shortauthor", "author", "shorteditor", "editor", "translator"),
  )

  let cms = ref("cms")
  assert(not ("labelname" in cms.derived))
  assert.eq("Chicago Manual of Style", cms.derived.labeltitle.value)
  assert.eq("shorttitle", cms.derived.labeltitle.source)
  assert.eq("Chicago Manual of Style", cms.derived.sorting.name_key)

  let jcg = ref("jcg")
  assert(not ("labelname" in jcg.derived))
  assert.eq("Computers and Graphics", jcg.derived.labeltitle.value)
  assert.eq("title", jcg.derived.labeltitle.source)

  let maintitle-default = ref("maintitle-only")
  assert.eq("Collected Works", maintitle-default.derived.labeltitle.value)
  assert.eq("maintitle", maintitle-default.derived.labeltitle.source)

  let source-override = ref("source-override")
  assert.eq("editor", source-override.derived.labelname.source)
  assert.eq("Addon Title", source-override.derived.labeltitle.value)
  assert.eq("titleaddon", source-override.derived.labeltitle.source)

  let ay = format-citation-authoryear()
  let ay-label = key => (ay.label-generator)(0, ref(key)).first()

  assert.eq((left_label: "CMS", label_date: "2003", extradate: none), ay-label("cms"))
  assert.eq((left_label: "CTAN", label_date: "n.d.", extradate: none), ay-label("ctan"))
  assert.eq((left_label: "Computers and Graphics", label_date: "2011", extradate: none), ay-label("jcg"))
  assert.eq((left_label: "KpV", label_date: "1788", extradate: none), ay-label("kant-kpv"))
  assert.eq((left_label: "Doe", label_date: "2024", extradate: none), ay-label("named-label"))
  let by-key(entries, key) = entries.find(entry => entry.entry_key == key)
  let deduped = label-sort-deduplicate(
    ("same-title-a", "same-title-b").map(ref),
    ay.label-generator,
    entry => entry.entry_key,
    0,
  )

  assert.eq((left_label: "STA", label_date: "2020", extradate: none), by-key(deduped, "same-title-a").style)
  assert.eq((left_label: "STB", label_date: "2020", extradate: none), by-key(deduped, "same-title-b").style)
  assert.eq(dictionary, type(by-key(deduped, "same-title-a").style))
  assert(not "label-repr" in by-key(deduped, "same-title-a"))
  assert.eq("STA 2020", by-key(deduped, "same-title-a").derived.label_key)

  let title-deduped = label-sort-deduplicate(
    ("same-title-title-a", "same-title-title-b").map(ref),
    ay.label-generator,
    entry => entry.entry_key,
    0,
  )

  assert.eq((left_label: "Same Title Only", label_date: "2020", extradate: "a"), by-key(title-deduped, "same-title-title-a").style)
  assert.eq((left_label: "Same Title Only", label_date: "2020", extradate: "b"), by-key(title-deduped, "same-title-title-b").style)

  let alpha = format-citation-alphabetic()
  let alpha-label = key => (alpha.label-generator)(0, ref(key)).first()

  assert.eq(((label: "CMS03"), "CMS03"), (alpha.label-generator)(0, ref("cms")))
  assert.eq(((label: "CTAN"), "CTAN"), (alpha.label-generator)(0, ref("ctan")))
  assert.eq(((label: "Com11"), "Com11"), (alpha.label-generator)(0, ref("jcg")))
  assert.eq(((label: "KpV"), "KpV"), (alpha.label-generator)(0, ref("kant-kpv")))
  assert.eq(((label: "DX24"), "DX24"), (alpha.label-generator)(0, ref("named-label")))
  let numeric = format-citation-numeric()
  assert.eq((kind: "shorthand", value: "KpV"), (numeric.label-generator)(0, ref("kant-kpv")).first())
  assert.eq((kind: "number", index: 1, format-string: "{}"), (numeric.label-generator)(0, ref("cms")).first())

  let numeric-order = ("cms": 0, "kant-kpv": 1, "ctan": 2, "jcg": 3, "numeric-extra": 4)
  let numeric-deduped = label-sort-deduplicate(
    ("cms", "kant-kpv", "ctan", "jcg", "numeric-extra").map(ref),
    numeric.label-generator,
    entry => numeric-order.at(entry.entry_key),
    0,
  )
  assert.eq((kind: "number", index: 1, format-string: "{}"), by-key(numeric-deduped, "cms").style)
  assert.eq((kind: "shorthand", value: "KpV"), by-key(numeric-deduped, "kant-kpv").style)
  assert.eq((kind: "number", index: 2, format-string: "{}"), by-key(numeric-deduped, "ctan").style)
  assert.eq((kind: "number", index: 3, format-string: "{}"), by-key(numeric-deduped, "jcg").style)
  assert.eq((kind: "number", index: 4, format-string: "{}"), by-key(numeric-deduped, "numeric-extra").style)

  let numeric-compact = format-citation-numeric(compact: true, compact-separator: "-")
  let numeric-compact-deduped = label-sort-deduplicate(
    ("cms", "kant-kpv", "ctan", "jcg", "numeric-extra").map(ref),
    numeric-compact.label-generator,
    entry => numeric-order.at(entry.entry_key),
    0,
  )
  let compact-entry = reference => (
    "ref-" + reference.entry_key,
    (kind: "reference-data", key: reference.entry_key, index: numeric-order.at(reference.entry_key), reference: reference),
  )
  assert.eq(
    "1, KpV, 2-4",
    content-to-string((numeric-compact.format-citation)(numeric-compact-deduped.map(compact-entry), "n", (:))),
  )

  let with-label(style, key, reference) = {
    let (style-data, label-key) = (style.label-generator)(0, reference)
    reference.insert("style", style-data)
    reference.derived.insert("label_key", label-key)
    ("ref-" + key, (kind: "reference-data", key: key, index: 0, reference: reference))
  }

  assert.eq("KpV", content-to-string((ay.format-citation)((with-label(ay, "kant-kpv", ref("kant-kpv")),), "n", (:))))
  assert.eq("KpV", content-to-string((numeric.format-citation)((with-label(numeric, "kant-kpv", ref("kant-kpv")),), "n", (:))))
}
