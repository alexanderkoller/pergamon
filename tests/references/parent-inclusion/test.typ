// Test mincrossrefs/minxrefs parent inclusion.
// Crossref children should see data inherited upstream by citegeist/biblatex;
// xref children should not inherit data from their parent.
#import "/lib.typ": *

#let bib = ```
@collection{cross-parent,
  editor       = {Parent, Paula},
  title        = {Crossref Parent},
  date         = {2020},
  publisher    = {Parent Press},
  location     = {Parent City},
}

@incollection{cross-child-a,
  author       = {Child, Alice},
  title        = {First Crossref Child},
  pages        = {1-10},
  crossref     = {cross-parent},
}

@incollection{cross-child-b,
  author       = {Child, Bob},
  title        = {Second Crossref Child},
  pages        = {11-20},
  crossref     = {cross-parent},
}

@periodical{journal-parent,
  editor       = {Journal, Jenny},
  title        = {Journal of Crossref Data},
  date         = {2024},
  volume       = {12},
  number       = {3},
}

@article{article-child,
  author       = {Article, Ada},
  title        = {Article Crossref Child},
  crossref     = {journal-parent},
}

@book{xref-parent,
  author       = {Reference, Riley},
  title        = {Xref Parent},
  date         = {2021},
  publisher    = {Reference Press},
  location     = {Reference City},
}

@book{xref-child-a,
  author       = {Child, Carol},
  title        = {First Xref Child},
  date         = {2022},
  xref         = {xref-parent},
}

@book{xref-child-b,
  author       = {Child, Dave},
  title        = {Second Xref Child},
  date         = {2023},
  xref         = {xref-parent},
}
```.text

#add-bib-resource(bib)

#refsection(style: authoryear-style(reference: (link-titles: false)))[
  #cite("cross-child-a", "cross-child-b", "article-child", "xref-child-a", "xref-child-b")
  #print-bibliography(sorting: "nyt")
]

#context {
  let keys = query(metadata).map(it => it.value)
    .filter(it => it.kind == "reference-data")
    .map(it => it.key)
  // Only one child of journal-parent was cited.
  assert.eq(keys.sorted(), (
    "article-child", "cross-child-a", "cross-child-b", "cross-parent",
    "xref-child-a", "xref-child-b", "xref-parent",
  ))
}

#import "/tests/helpers.typ": reference-metadata
#context {
  let rows = reference-metadata()
  let entry(key) = rows.find(row => row.key == key).reference
  let child = entry("cross-child-a")
  assert.eq(child.fields.publisher, "Parent Press")
  assert.eq(child.fields.booktitle, "Crossref Parent")
  assert.eq(child.parsed.editor.first().family, "Parent")
  assert.eq(child.parsed.date.start.year, 2020)
  assert.eq(child.derived.labelname.source, "author")
  // The journal itself is below threshold, but inheritance still applies.
  let article = entry("article-child")
  assert.eq(article.fields.journaltitle, "Journal of Crossref Data")
  assert.eq(article.parsed.date.start.year, 2024)
  assert("publisher" not in entry("xref-child-a").fields)
  assert.eq(entry("xref-child-a").parsed.date.start.year, 2022)
}
