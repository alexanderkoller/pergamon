#import "/lib.typ": *
#import "/src/bibtypst.typ": preprocess-reference, per-reference, label-sort-deduplicate

#let prepare(entry) = preprocess-reference(entry, ("shortauthor", "author", "shorteditor", "editor", "translator"))

#let render(ref, ..options) = {
  let formatter = format-reference(..options)
  formatter(ref)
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

// Keep the elements when testing label targets and page positions.
#let reference-anchors() = query(metadata).filter(m =>
  type(m.value) == dictionary and m.value.at("kind", default: none) == "reference-data"
)

#let reference-metadata() = reference-anchors().map(m => m.value)
