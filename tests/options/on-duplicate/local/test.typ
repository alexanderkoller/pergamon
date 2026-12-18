#import "/lib.typ": *
#import "/tests/helpers.typ": reference-metadata

#add-bib-resource("@manual{x,author={Ann West},title={Global},date={1999}}", source-id: "global")
#for policy in ("keep-first", "keep-last") {
  refsection(style: authoryear-style())[
    #add-bib-resource("@manual{x,author={Bob North},title={First},date={2000}}",
      local: true, source-id: "first")
    #add-bib-resource("@manual{x,editor={Cam East},title={Last},date={2001}}",
      local: true, source-id: "last", on-duplicate: policy)
    #cite("x")
    #print-bibliography()
  ]
}
#refsection(style: authoryear-style())[#cite("x") #print-bibliography()]
#context {
  let refs = reference-metadata().map(row => row.reference)
  assert.eq(refs.map(r => r.fields.source-id), ("first", "last", "global"))
  assert.eq(refs.map(r => r.style.left_label), ("North", "East", "West"))
  assert.eq(refs.map(r => r.parsed.date.start.year), (2000, 2001, 1999))
  assert("author" not in refs.at(1).parsed)
}
