#import "/lib.typ": *
#import "/src/bibtypst.typ": preprocess-reference, per-reference, label-sort-deduplicate

#let prepare(entry) = preprocess-reference(entry, ("shortauthor", "author", "shorteditor", "editor", "translator"))

#let render(ref, ..options) = {
  let formatter = format-reference(reference-label: (i, r) => none, ..options)
  formatter(0, ref).first()
}

#let labeled(style, refs, sort: r => 0, start: 0) = {
  let generate = if "global-label-generator" in style {
    style.global-label-generator
  } else {
    per-reference(style.label-generator)
  }
  let (result, _) = label-sort-deduplicate(refs, generate, sort, start)
  result
}

#let citation(style, refs, form, ..options) = {
  let entries = refs.enumerate().map(((i, r)) => {
    if type(r) == str { r } else {
      ("ref-" + r.entry_key, (kind: "reference-data", key: r.entry_key, index: i, reference: r))
    }
  })
  content-to-string((style.format-citation)(entries, form, options.named()))
}

#let reference-metadata() = query(metadata).map(it => it.value).filter(v =>
  type(v) == dictionary and v.at("kind", default: none) == "reference-data"
)
