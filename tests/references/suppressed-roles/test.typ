#import "/lib.typ": pergamon-dev
#import "/src/bibstrings.typ": default-long-bibstring

#let names = ((family: "Doe", given: "Jane"),)
#let ref = (parsed: (editor: names, translator: names))
#let options = (
  use-editor: true,
  use-translator: true,
  suppressed-fields: ("editor", "translator"),
  bibstring: default-long-bibstring,
  format-functions: (:),
)

#assert.eq((pergamon-dev.editor-others)(ref, options), none)
#assert.eq((pergamon-dev.translator-others)(ref, options), none)
