#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, render
#add-bib-resource(```
@manual{doe,author={Doe, Jane},title={A}}
@manual{single,author={Doe},title={B}}
@manual{prefix,author={given=Arnold, prefix=van, family=Gennep, useprefix=true},title={C}}
@manual{suffix,author={Smith, Jr., John},title={D}}
@manual{accent,author={Özil, Mesut},title={F}}
@manual{corp,author={{World Health Organization}},title={G}}
@manual{multi,author={given=María, prefix=de la, family=Cruz, useprefix=true},title={H}}
@manual{initials,author={given=Jean Pierre Simon, family=Rousse, given-i=JPS},title={I}}
@manual{truncated,author={Doe and Roe and Fox and others},title={J}}
```.text)
#context {
  let ay = format-citation-authoryear()
  let alpha = format-citation-alphabetic()
  for (key, family, abbreviation) in (
    ("doe","Doe","Doe"), ("single","Doe","Doe"), ("prefix","van Gennep","vGen"),
    ("suffix","Smith","Smi"), ("accent","Özil","Özi"),
    ("corp","World Health Organization","Wor"), ("multi","de la Cruz","dlCru"), ("initials","Rousse","Rou"),
  ) {
    let ref = prepare(bibliography.get().at(key))
    let name = ref.parsed.author.first()
    if key == "initials" { assert.eq(format-name-formatstr(name, format: "{g}"), "JPS") }
    assert.eq(family-names(ref.parsed.author), (family,))
    assert.eq((ay.label-generator)(0, ref).first().left_label, family)
    assert.eq((alpha.label-generator)(0, ref).first().label, abbreviation)
    for fmt in ("{family}, {given}", "{given} {prefix} {family} {suffix}", "({g} {family})") {
      let text = format-name(name, "author", parse-name-format(fmt))
      assert.eq(text, format-name-formatstr(name, format: fmt))
      assert(not text.contains("  "))
      assert.eq(content-to-string(render(ref, name-format: fmt)), text.trim(".", at: end) + ". " + ref.fields.title + ".")
    }
  }
  let ref = prepare(bibliography.get().truncated)
  for (min, max, expected) in ((1,1,"Doe"), (1,2,"Doe"), (2,2,"Doe, Roe"), (1,3,"Doe, Roe, Fox"), (3,2,"Doe, Roe, Fox")) {
    let style = format-citation-authoryear(minnames: min, maxnames: max)
    let label = (style.label-generator)(0, ref).first().left_label
    assert.eq(label, expected + " et al.")
    let row = content-to-string(render(ref, minnames: min, maxnames: max))
    assert.eq(row, label + " J.")
  }
}
