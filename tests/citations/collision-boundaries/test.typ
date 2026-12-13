// #193: Distinct visible labels can share the same flattened collision key.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, labeled, citation
#add-bib-resource("@manual{a,title={Alpha Beta},date={2020}} @manual{b,title={Alpha},date={2021}}")
#context {
  // Both flatten to "Alpha Beta 2020" with a space as the internal delimiter.
  let style = format-citation-authoryear(
    format-date: (date, ref, ..args) => if ref.entry_key == "a" { "2020" } else { "Beta 2020" },
    author-year-separator: ", ",
  )
  let refs = labeled(style, bibliography.get().values().map(prepare))
  assert.eq(citation(style, refs, "n"), "Alpha Beta, 2020; Alpha, Beta 2020")
}
