#import "@preview/tidy:0.4.3"
#import "@preview/datify:0.1.4": custom-date-format
#import "@preview/zebraw:0.5.5": *
#import "lib.typ": * // current version of Pergamon
#let dev = pergamon-dev
#import "web/manual.typ" as manual
#let listing = manual.listing.with(zebraw)
#let zebraw(..args) = context {
  let code = listing(..args)
  if target() == "paged" { block(breakable: false, code) } else { code }
}

#let darkblue = blue.darken(20%)
#show link: set text(fill: darkblue)
#show ref: set text(fill: darkblue)
#set text(size: 12pt)
#set par(justify: true)
// #show raw: set block(fill: luma(230), inset: 6pt, width: 100%)

#let todo(x) = text(fill: red, [*(#x)*])
#let issue(id) = link("https://github.com/alexanderkoller/pergamon/issues/" + str(id))[issue \##id]

#let date = custom-date-format(datetime.today(), "DD Month YYYY", "en")
#let version = sys.inputs.at("version", default: toml("typst.toml").package.version)
#let development = sys.inputs.at("edition", default: "") == "dev"

#let bibtypst = "Pergamon"
#let pergamon = bibtypst
#let biblatex = "BibLaTeX"
#let bibtex = "BibTeX"

#let unfinished-color = red.transparentize(80%)
#let unfinished(x) = box(inset: 6pt, stroke: black, fill: unfinished-color)[
  #place(top+right, dy: -6pt - 1em - 4pt, dx: 6pt)[#box(stroke: black, fill: unfinished-color, inset: 4pt, [*FINISH ME!*])]
  #x
]

// #let llm-content(x) = box(inset: 6pt, fill: rgb("#eaf4ff"), stroke: 1pt, width: 100%)[#x]

#let llm-content(x) = if sys.inputs.at("review", default: "") == "pdf" { x } else [
  #text(fill: red)[*LLM GENERATED SECTION FOLLOWS*]

  #x
]

#let scope = (
  "bibtypst": bibtypst,
  "bibtex": bibtex,
  "biblatex": biblatex,
  "pergamon": bibtypst,
  "zebraw": zebraw,
  "issue": issue,
  "todo": todo,
  "unfinished": unfinished
)

// for the examples
#add-bib-resource(read("bibs/bibliography.bib"))

#context if target() == "paged" { align(center)[
  #text(size: 24pt)[*#bibtypst*]\
  #v(0em)
  #biblatex\-inspired bibliography management for Typst\
  https://github.com/alexanderkoller/pergamon
  #v(0.5em)
  #if development { [Development] } else { [v#version] }, #date\
  #link("https://www.coli.uni-saarland.de/~koller/")[Alexander Koller]
] }



#show heading: set block(above: 2em, below: 1em)

#context if target() == "paged" { outline(depth: 2) }

#show heading.where(level: 1): set heading(numbering: "1.1")
#show heading.where(level: 2): set heading(numbering: "1.1")

= Introduction

#bibtypst is a package for typesetting bibliographies in Typst.
It is inspired by #link("https://ctan.org/pkg/biblatex")[BibLaTeX], in that
the way in which it typesets bibliographies can be easily customized
through Typst code. Like Typst's regular bibliography management model,
#bibtypst can be configured to use different styles for typesetting
references and citations; unlike it, these styles are all defined through
Typst code, rather than CSL.

#bibtypst has a number of advantages over the builtin Typst bibliographies:

- #bibtypst styles are simply pieces of Typst code and can be easily configured or modified.
- The document can be easily split into different `refsection`s, each of which can have its own bibliography
  (similar to #link("https://typst.app/universe/package/alexandria/")[Alexandria]). Unlike in Alexandria,
  you do not have to manually add bibliography prefixes to your citations.
- Paper titles can be automatically made into hyperlinks -- as in #link("https://typst.app/universe/package/blinky/")[blinky], but much more flexibly and correctly.
- Bibliographies can be filtered, and bibliography entries programmatically highlighted, which is useful e.g. for CVs.
- References retain nonstandard #bibtex fields (#link("https://github.com/typst/hayagriva/issues/240")[unlike in Hayagriva]),
  making it e.g. possible to split bibliographies based on keywords.

I have used #pergamon for a number of nontrivial bibliographic scenarios, but I
welcome your comments so that I can make it work more generally. #biblatex is a
very complex library to replicate, and I would like to prioritize features that
people actually care about.

#link("https://en.wikipedia.org/wiki/Pergamon")[Pergamon] was an ancient Greek city state in Asia Minor.
Its library was second only to the Library of Alexandria around 200 BC.

= Example
<sec:example>

The following piece of code typesets a bibliography using #bibtypst.
(You can try out a more complex example yourself: download #link("https://github.com/alexanderkoller/pergamon/blob/main/example.typ")[example.typ from Github]\;
see also #link("https://github.com/alexanderkoller/pergamon/blob/main/example.pdf")[the generated PDF].)


#let example-import = if development { "lib.typ" } else { "@preview/pergamon:" + version }
#let example-raw = "#import \"PACKAGE\": *

#add-bib-resource(read(\"bibliography.bib\"))

#refsection(style: numeric-style())[
  ... some text here ...
  #cite(\"bender20:_climb_nlu\")

  #print-bibliography()
]".replace("PACKAGE", example-import)

#zebraw(lang: false, raw(example-raw, lang: "typ", block: true))




#figure(
  manual.preview[
    #set align(left)

    #refsection(style: numeric-style())[
      ... some text here ... #cite("bender20:_climb_nlu")
      #v(-1em)

      #print-bibliography(
       outlined: false
      )
    ]
  ],
  placement: top,
  caption: [Example bibliography typeset with #bibtypst (`numeric` style).]
) <fig:example-output>

This will generate the output shown in @fig:example-output. Let's go through the different
parts of this code one by one.

The first relevant function that is called here is `add-bib-resource`. It parses a #bibtex file
and adds all the #bibtex entries to #bibtypst's internal list of references. Notice that you have to
`read` the #bibtex file yourself and pass its contents to `add-bib-resource` as a string. This is
because Typst packages can't access files in your working directory for security reasons.

We then create a `refsection`. A `refsection` is a section of Typst content that shares a bibliography.
#bibtypst tracks the citations within each refsection
separately and prints only those references that were cited within the current refsection when you call
`print-bibliography`.

The actual citation is generated by the call `cite("bender20:_climb_nlu")`. #bibtypst currently does not use the
regular Typst citation syntax `@bender20:_climb_nlu` for a number of reasons (see #issue(40)). Instead you call
#bibtypst's `cite` function, with the key of the #bibtex entry as a string (not a Typst label).
Note that this is not the same as Typst's builtin #link("https://typst.app/docs/reference/model/cite/")[cite] function, which is overwritten
by #bibtypst.

The call to `refsection` has a parameter `style`, to which we passed `numeric-style()`.
This specifies the _style_ that should be used to typeset citations and bibliographies
in this refsection. _Numeric_ is one of the three builtin styles of #pergamon; the
two others, _alphabetic_ and _authoryear_, will be demonstrated below.
The call to `print-bibliography` at the end of the refsection typesets all
the references that were cited in this refsection; the style controls how exactly
it typesets the references.

Observe that `numeric-style()` has an opening and closing bracket after the function name,
indicating that we want to use the numeric style with its default parameters.
You can customize how #pergamon typesets citations and references by passing
different arguments to the styles; modifying the builtin citation and reference
styles; and even implementing your own styles from scratch. This is explained below.



= #bibtypst styles

#bibtypst is highly configurable with respect to the way that references and citations are rendered.
Its defining feature is that the _styles_ that control the rendering process are defined as ordinary
Typst functions, rather than in CSL.

There are two different types of styles in #bibtypst:

- _Reference styles_ define how the individual references are typeset in the bibliography.
- _Citation styles_ define how citations are typeset in the text.

#bibtypst comes with one predefined reference style and three predefined citation styles. We will explain these below,
and then we will sketch how to define your own custom styles.

For convenience, a matching reference style and citation style can be packaged
into a _style bundle_. When we passed `style: numeric-style()` in the example
of @sec:example, we specified a style bundle for the refsection.  While this section focuses on
explaining the reference and citation styles separately, you will probably
mostly use style bundles in practice. They are explained in @sec:style-bundles.


== Specifying styles

#llm-content[
Pass a style bundle to `refsection`. In @sec:example, `numeric-style()`
numbers the references and uses the same labels in the text and the
bibliography (\[1\], \[2\], and so on).

You can also put the two parts of the bundle together yourself. The
following definition gives the same result as `numeric-style()`:

#zebraw(lang: false,
```typ
#let style = (
  citation-style: format-citation-numeric(),
  reference-style: format-reference(),
)

#refsection(style: style)[
  ... some text here ... #cite("bender20:_climb_nlu")
  #print-bibliography()
]
```)

The citation style supplies the numbers and the brackets. The reference
style formats the text that follows each number. To change just that text
in one bibliography, pass a different `format-reference` function to
`print-bibliography`, as in @sec:builtin-reference.
]

== Builtin reference style
<sec:builtin-reference>

The builtin reference style is defined by the `format-reference` function. This reference style aims to replicate
the default style of #biblatex.

The builtin reference style can currently render all #biblatex entry types (article, inproceedings, etc.) except for `set`.
These are explained in more detail in Section 2.1.1 of the #link("https://ctan.org/pkg/biblatex")[#biblatex documentation].
Entry type aliases are resolved as in #biblatex (e.g. `software` to `misc`).


#figure(
  manual.preview[
    #set align(left)
    #refsection(style: numeric-style())[
      ... some text here ... #cite("bender20:_climb_nlu")
      #v(-1em)

      #print-bibliography(
       format-reference: format-reference(
          print-date-after-authors: true,
          format-quotes: it => it
       ),
       outlined: false,
      )
    ]
  ],
  placement: top,
  caption: [Bibliography with the configuration of @sec:builtin-reference.]
) <fig:modified-example-output>

The builtin `format-reference` function can be customized by passing arguments to it.
These arguments are explained in detail in @sec:package:builtin-reference. As one example,
the following arguments will change the output of the example above to look like in @fig:modified-example-output:

#zebraw(lang: false,
```typ
#print-bibliography(
  format-reference: format-reference(
    print-date-after-authors: true,
    format-quotes: it => it
  ),
)
```)

We passed `true` for the argument `print-date-after-authors`. This moved the year from the end of the
reference to just after the authors and put it in brackets.

We also passed the function `it => it` as the
`format-quotes` argument. The builtin reference style surrounds all papers that are contained in bigger
collections (in this case, a volume of conference proceedings) in quotes by applying the `format-quotes` function.
By replacing the default `format-quotes` function with the identity function, we can make the quotes disappear
in the output.

// #bibtypst exploits Typst's ability to pass functions as arguments quite heavily. This makes it cleaner in some ways
// than #biblatex, which is built on top of LaTeX, whose macros are much less flexible.


== Builtin citation styles
<sec:builtin-citation-styles>

#bibtypst comes with three builtin citation styles: _alphabetic_, _numeric_, and _authoryear_.
These replicate the #biblatex styles of the same names (see e.g. the #link("https://www.overleaf.com/learn/latex/Biblatex_bibliography_styles")[examples on Overleaf]).

Unlike in Typst's regular bibliography mechanism, you write `#cite("key")` to insert a citation into your document
when you use #bibtypst, _not_ `#cite(<key>)`.
#pergamon replaces this citation command by a citation string, which depends
on the citation style you use.

#llm-content[
Compare the same paper in @fig:example-output, @fig:example-alphabetic and
@fig:example-authoryear. The _numeric_ style uses \[1\]. The _alphabetic_
style combines the authors’ initials and the last two digits of the year
to give \[BK20\]. Both styles repeat the label beside the entry in the
bibliography. The _authoryear_ style prints (Bender and Koller 2020) in
the text and leaves the entry unlabelled.

To change how a citation looks, pass the options listed in
@sec:package:builtin-citation to the bundle’s `citation` argument.
For example, this style prints “Bender and Koller `[2020]`” for a textual citation.

#zebraw(lang: false,
```typ
#let style = authoryear-style(
  citation: (format-parens: nn(it => [[#it]])),
)
```)
]


#figure(
  manual.preview[
    #set align(left)

    #refsection(style: alphabetic-style())[
      ... some text here ... #cite("bender20:_climb_nlu")
      #v(-1em)

      #print-bibliography(
       outlined: false
      )
    ]
  ],
  placement: top,
  caption: [Bibliography with the `alphabetic` citation style.]
) <fig:example-alphabetic>


#figure(
  manual.preview[
    #set align(left)

    #refsection(style: authoryear-style())[
      ... some text here ... #cite("bender20:_climb_nlu")
      #v(-1em)

      #print-bibliography(
       outlined: false
      )
    ]
  ],
  placement: top,
  caption: [Bibliography with the `authoryear` citation style.]
) <fig:example-authoryear>


=== Citation forms

Each citation style offers you different _citation forms_ for presenting your citation.
These are documented in @fig:citation-forms. Citation forms are selected using
the optional `form` argument to the `cite` function:

#zebraw(lang: false,
```typ
#cite("bender20:_climb_nlu", form: "t")
```
)

If you do not specify a citation form, the `auto` citation forms will be used. For your
convenience, #biblatex defines the functions `citet`, `citep`, `citen`, and `citeg`, which all
just call `cite` with the respective citation form.



#figure(
  table(columns: 4,
    align: left + horizon,
    // column-gutter: 1em,
    inset: (x: 1em, y: 0.7em),
    // stroke: none,
    fill: (_, y) => if calc.odd(y) { rgb("EAF2F5") },

    [], [*authoryear*], [*alphabetic*], [*numeric*],
    [`auto`], [(Bender and Koller 2020)], [[BK20]], [[1]],
    [p], [(Bender and Koller 2020)], [--], [--],
    [t], [Bender and Koller (2020)], [--], [--],
    [g], [Bender and Koller's (2020)], [--], [--],
    [name], [Bender and Koller], [--], [--],
    [year], [2020], [--], [--],
    [n], [Bender and Koller 2020], [BK20], [1]
  ),
  placement: top,
  caption: [Citation forms.]
) <fig:citation-forms>



=== Citation options

You can pass extra named arguments to the Pergamon citation commands
`cite`, `citet`, etc. These arguments will be passed as _options_ to the
citation formatter. For instance, the following citation will render as
"(see Bender et al. 2020, p. 3)":

#zebraw(lang: false,
```typ
#cite("bender20:_climb_nlu", prefix: "see", suffix: "p. 3")
```
)

Currently, the only builtin citation style that supports such arguments
is the _authoryear_ style. It accepts the `prefix` and `suffix` options,
as in the example. You can still pass options
to the other citation styles; they will simply ignore them.


== Customizing the reference style
<sec:customizing-style>

You can deeply customize how the default reference style in #pergamon typesets the individual references. Your first stop should be to look into the parameters of
`format-reference` and `print-bibliography`, see @sec:package:main and @sec:package:builtin-reference.

If this is not flexible enough, you can modify the behavior of the default reference style
by defining how specific pieces of references are typeset.
The default style defines a variety of functions in #link("https://github.com/alexanderkoller/pergamon/blob/main/src/reference-styles.typ")[reference-styles.typ]
 that typeset pieces of the reference; for instance,
the function `journal-issue-title` displays the title and issue of a journal and connects them correctly with
commas and periods. At the extreme end of the spectrum, the function `driver-X` renders a complete
#bibtex entry of type `X` (e.g. `driver-article` renders journal article references).
You can use the parameter `format-functions` in `format-reference` (see @sec:package:builtin-reference) to override
these formatting functions.



#figure(
  manual.preview[
    #set align(left)
    #refsection(style: authoryear-style())[
      ... some text here ... #cite("bender20:_climb_nlu")
      #v(-1em)

      #print-bibliography(
       format-reference: format-reference(
          print-date-after-authors: true,
          format-functions: (
            "maybe-with-date": (reference, options) => {
              name => {
                periods(
                  name,
                  (dev.date-with-extradate)(reference, options)
                )
              }
            },
          )
       ),
       outlined: false,
      )
    ]
  ],
  placement: top,
  caption: [Bibliography with modified format-functions.]
) <fig:example-acl>


An example is shown in @fig:example-acl; this reference style replicates that of the #link("https://www.aclweb.org/portal/acl")[ACL conferences],
which typesets the year after the author, separated by periods. To achieve this format, you can override the formatting function `maybe-with-date`
as shown below:

#zebraw(lang: false,
```typ
#let dev = pergamon-dev

#print-bibliography(
  format-reference: format-reference(
    print-date-after-authors: true,
    format-functions: (
      "maybe-with-date": (reference, options) => {
        name => {
          periods(name, (dev.date-with-extradate)(reference, options))
        }
      },
    ),
  ),
)
```)

This is actually one of the more complex formatting functions. Like all formatting functions, it takes the `reference` and the usual
`options` as argument. However, most other formatting functions just return some Typst content. By contrast, the drivers for the
entry types call `maybe-with-date` as a function that takes the rendered author name as input and returns content. By default,
`maybe-with-date` attaches the year and extradate to the author name, separated by parentheses, if the option `print-date-after-authors`
is specified. The code above replaces this default implementation of `maybe-with-date` with a function that takes the author name as
argument and attaches the date and extradate with a period. The drivers for the entry types will now call this function instead of
the default one.

The formatting functions that can be overridden are exactly those that start with `with-default` in #link("https://github.com/alexanderkoller/pergamon/blob/main/src/reference-styles.typ")[reference-styles.typ]. That file will also give you hints on which formatting function you have to override for the effect you want.
#llm-content[
Importing #pergamon with `: *` makes the dictionary `pergamon-dev` available.
For example, the code above uses `pergamon-dev.date-with-extradate`.
The date helpers in @sec:date-helpers are available both by name
and through this dictionary. You can call `default-format-date` directly
or select the same function as `pergamon-dev.default-format-date`.
]

== Implementing your own styles from scratch
<sec:custom-styles>

If the customization options of the `format-functions` parameter are not enough for you,
you can also define your own #bibtypst style
-- either a reference style or a citation style or both. It is recommended to look at the
default styles in #link("https://github.com/alexanderkoller/pergamon/blob/main/src/citation-styles.typ")[citation-styles.typ]
and #link("https://github.com/alexanderkoller/pergamon/blob/main/src/reference-styles.typ")[reference-styles.typ]
 to get a clearer picture.

#llm-content[
A _reference style_ is a function that takes a reference dictionary
(@sec:reference) and returns the text of one bibliography entry. For
example, `ref => ref.fields.title` prints only the title. If you need the
entry’s position, use `ref.derived.index`. The first entry has index 0
unless you specify an offset with `resume-after`.

A _citation style_ is a dictionary of three functions. Consider a style
that cites each work by its #bibtex key, for example \[smith2020\].

#zebraw(lang: false,
```typ
#let by-key = (
  label-generator: (i, ref) => (
    (key: ref.entry_key), ref.entry_key
  ),
  reference-label: (i, ref) => [[#ref.style.key]],
  format-citation: (items, form, options) => {
    let keys = items.map(item => {
      if type(item) == str { return "?" + item + "?" }
      if type(item) == dictionary { return item.key }
      let (dest, data) = item
      link(label(dest), data.reference.style.key)
    })
    [[#keys.join(", ")]]
  },
)
```)

- The _label generator_ supplies the key that the two other functions
  read as `reference.style.key`.
- The _reference labeler_ takes `(index, reference)` and prints the label
  beside the entry. Return `none` for an unlabelled bibliography.
- The _citation formatter_ receives the items, citation form and options
  passed to `cite` (@sec:builtin-citation-styles). A resolved item pairs
  a link destination with the entry’s metadata. An undefined key arrives
  as a string. A key awaiting layout arrives as a dictionary with a
  `key` field. Here all forms use square brackets.

=== Choosing a label generator
<sec:generators>

Choose `label-generator` for a single work, as in `by-key`. Choose
`global-label-generator` when a label depends on other works in the list. A citation style supplies exactly one of these functions.

- `label-generator(index, reference)` receives the zero-based position
  and one reference dictionary. It returns a pair `(style-data, label-key)`.
  #pergamon saves the dictionary `style-data` as `reference.style` and uses
  the string `label-key` to sort by label and to detect identical labels.
  In the example, both come from the same #bibtex key.
- `global-label-generator(start-index, references)` receives the starting
  index and an array of all the selected references. It returns a pair
  `(labels, next-index)`. The array `labels` contains one
  `(style-data, label-key)` pair per reference, in input order.
  `next-index` is the starting index for a subsequent bibliography
  with `resume-after: auto`.

For example, suppose the middle work in a list of three has the fixed
abbreviation `shorthand={CMS}` (@sec:shorthands). The numeric style
assigns `[1]`, `[CMS]`, `[2]`. Its generator starts at 0 and returns 2
as the next index because only two works used numbers. Numbering
therefore continues at `[3]`.

#pergamon first generates keys for sorting. Works with identical keys
receive `reference.derived.extradate` in sorted order (0 for “a”, 1 for
“b”, etc.). The generator runs again in that order so it can include
the suffix. Both calls start at the same index. Only the second sets
the next index.
]

== Style bundles
<sec:style-bundles>

#llm-content[
To use the citation style from @sec:custom-styles with the built-in
reference style, put both in a dictionary and pass it to `refsection`:

#zebraw(lang: false,
```typ
#let style = (
  citation-style: by-key,
  reference-style: format-reference(),
)
#refsection(style: style)[
  #cite("bender20:_climb_nlu")
  #print-bibliography()
]
```)

The bundle keeps the citation formatter, label generator and reference
labeler together under `citation-style`. You can switch from `by-key` to
`format-citation-numeric()` without changing the reference style.
Each built-in bundle already pairs a citation style with `format-reference()`.
]

#align(center)[
#table(columns: 2,
    align: left + horizon,
    inset: (x: 1em, y: 0.7em),
    [*citation style*], [*style bundle*],
    [`format-citation-numeric`], [`numeric-style`],
    [`format-citation-alphabetic`], [`alphabetic-style`],
    [`format-citation-authoryear`], [`authoryear-style`],
)
]

#llm-content[
Use `reference` to customize the bibliography entries and `citation` to
customize the citations. For example, you can get the result in
@fig:modified-example-output by setting both reference options on the
bundle:
]

#zebraw(lang: false,
```typ
#let style = numeric-style(
  reference: (
    print-date-after-authors: true,
    format-quotes: it => it
  )
)

#refsection(style: style)[
  ... some text here ...
  #cite("bender20:_climb_nlu")

  #print-bibliography()
]
```)


= Advanced usage

#v(-1em)
== Multiple refsections

A #bibtypst document consists of one or more `refsection`s. Each refsection is a segment of the document
that shares a bibliography: #bibtypst collects all citations within each refsection and prints them in the
refsection's bibliography. This allows you to have multiple bibliographies per document, as in the well-known
#link("https://typst.app/universe/package/alexandria/")[Alexandria] package.

#llm-content[
You can cite the same key in several refsections. #pergamon gives each
refsection its own identifier so each citation links to the entry in its
own bibliography. You can use a different style in each refsection or
omit `style` to reuse the preceding bundle.
]

You may use `print-bibliography` only inside a `refsection`. If your document has only a single
refsection, you can configure it through a document show rule, like this:

#zebraw(lang: false,
```typ
#show: refsection.with(style: numeric-style())

#add-bib-resource(read("bibliography.bib"))
#cite("bender20:_climb_nlu")
#print-bibliography()
```)



== Styling the bibliography

#llm-content[
Each bibliography entry is a paragraph. Use `set par` to style these
paragraphs and `spacing` to set the distance between entries. For example:

#zebraw(lang: false,
```typ
#set par(hanging-indent: 1em)
#print-bibliography(spacing: 0.5em)
```)

For numbered or alphabetic entries, #pergamon reserves enough space for
the widest label. Use `label-width` to set a fixed width and `label-sep`
to change the gap between the label and the text.
]

== Styling individual references
<sec:styling-individual-references>

The default reference style of #pergamon gives you fine-grained control over the way the
individual fields of a reference are rendered. A _field formatter_ is a function with parameters
`(value, reference, field, options, style)`, where `field` is the name and `value` is the value
of a field in the reference; `reference` is the entire reference dictionary; `options` are the
options that were passed to the reference style; and `style` is an optional style specification
for the field. The field formatter is expected to return content representing the field's value.

You can override the formatters for specific fields by using the `format-fields` parameter
of `format-reference`. The argument should be a dictionary that maps field names to field formatters.
One use of this mechanism is to highlight specific authors in a reference. For instance, to
highlight my name in a reference, I could use the following call:

#zebraw(lang: false,
```typ
#format-reference(
  format-fields: (
    "author": (dffmt, value, reference, field, options, style) => {
      let formatted-names = value.map(d => {
        let highlighted = (d.family == "Koller")
        let name = format-name-formatstr(d, format: "{given} {family}")
        if highlighted { strong(name) } else { name }
      })

      concatenate-names(formatted-names, maxnames: 999)
    }
  )
)
```)

#figure(
  manual.preview[
    #set align(left)
    #refsection(style: authoryear-style())[
      #hide[
      ... some text here ... #cite("bender20:_climb_nlu")
      ]
      #v(-2em)

      #print-bibliography(
      title: none,
       format-reference: format-reference(
          format-fields: (
            // highlight my name in all references
            "author": (dffmt, value, reference, field, options, style) => {
              let formatted-names = value.map(d => {
                let highlighted = (d.family == "Koller")
                let name = format-name-formatstr(d, format: "{given} {family}")
                if highlighted { strong(name) } else { name }
              })

              concatenate-names(formatted-names, maxnames: 999)
            },
          )
       ),
      )
    ]
  ],
  // box(stroke: 1pt)[#image("docs/materials/highlighted-author.png", width: 100%)],
  placement: top,
  caption: [Reference with highlighted author.]
) <fig:highlighted-author>

This will produce output as in @fig:highlighted-author.

Another effect that can be achieved by overriding field formatters is to change the
presentation of the volume and number of the journal in which an article appears. Here's how
the default presentation "VOL.NUM" can be replaced with "vol. VOL, no. NUM":

#zebraw(lang: false,
```typ
#format-reference(
  volume-number-separator: ", ",
  format-fields: (
    "volume": (dffmt, value, reference, field, options, style) => {
      if reference.entry_type == "article" {
        [vol. #value]
      } else {
        dffmt(value, reference, field, options, style)
      }
    },

    "number": (dffmt, value, reference, field, options, style) => {
      if reference.entry_type == "article" {
        [no. #value]
      } else {
        dffmt(value, reference, field, options, style)
      }
    },
  )
)
```)

Note that this implementation makes use of the `dffmt` argument, which receives the
default implementation of the field formatters for volume and number, respectively, so
that we can delegate the formatting of the field for references that are not journal articles.

One special case that is not covered by field formatters arises in the case of subtitles.
In #biblatex, the titles of journals, books, special issues, and multi-volume books can have
optional subtitles. If both are specified, #pergamon concatenates the title and subtitle
with the `subtitlepunct` argument, e.g. to "Title: Subtitle". It then applies a formatting function
to the entire concatenated title and subtitle; for instance, `format-journaltitle` defaults to
setting the title and subtitle in italics. You can override the default behavior by passing
your own functions in these arguments.

== Sorting the bibliography

You can furthermore control the order in which references are presented in the bibliography.
To this end, you can pass a sorting string in the `sorting` argument of `print-bibliography`.
You can also reverse the order in which the references are displayed with the `reversed` parameter.
See the documentation of this argument in @sec:package-doc for details.

== Styling the citations
<sec:styling-citations>

Citations in #bibtypst are #link("https://typst.app/docs/reference/model/link/")[link] elements
that point to the location where the reference is typeset in the bibliography.
They can be styled using show rules. However, it is
not entirely trivial to distinguish a `link` element that represents a #bibtypst citation from
any other `link` element (referring e.g. to a website). #bibtypst therefore provides a function
 `if-citation` which will make this distinction for you. The following piece of code
typesets all #bibtypst citations in blue:

#zebraw(lang: false,
```typ
  #show link: it => if-citation(it, value => {
    set text(fill: blue)
    it
  })
```)

The `value` argument contains metadata about the citation; `value.reference` is the
reference dictionary (see @sec:reference). You can use this information to style citations conditionally.
For instance, in order to typeset all citations to my own papers in green and all other
citations in blue, I could write:

#zebraw(lang: false,
```typ
#show link: it => if-citation(it, value => {
  if "Koller" in family-names(value.reference.parsed.author) {
    set text(fill: green)
    it
  } else {
    set text(fill: blue)
    it
}})
 ```)


== Showing the entire bibliography

It is sometimes convenient to display the entire bibliography, and not just those
references that were actually cited in the current refsection. You can instruct
`print-bibliography` to do this using the `show-all` argument:

#zebraw(lang: false,
```typ
#print-bibliography(
  format-reference: format-reference(),
  show-all: true
)
```)

To obtain finer control over the bibliography entries that are shown, you can
use the `filter` argument. This function receives a #link(<sec:reference>)[reference dictionary] as
its argument and returns `true` if this reference should be included in the bibliography
and `false` otherwise. For instance, the following call shows all journal articles
and nothing else:

#zebraw(lang: false,
```typ
#print-bibliography(
  format-reference: format-reference(),
  show-all: true,
  filter: reference => reference.entry_type == "article"
)
```)

#llm-content[
== Shorthands and other citation labels
<sec:shorthands>

To cite a work by a fixed abbreviation in all three styles, give it a
`shorthand` in your #bibtex file.

#zebraw(lang: false,
```bibtex
@manual{cms, title={The Chicago Manual of Style},
  date={2003}, shorthand={CMS}}
```)

Now `#cite("cms")` gives `[CMS]` in the numeric and alphabetic styles
and `(CMS)` in the author-year style. The full title still appears in
the bibliography.

If you want the year to appear as well, replace `shorthand={CMS}` with
`label={CMS}`. The same entry now gives `[CMS03]` and `(CMS 2003)`.
The numeric style assigns an ordinary number. With a named author,
the author-year style prefers that name to `label`.

Use `shortauthor` or `shorteditor` for an abbreviated name. For an
anonymous work without a label, `shorttitle` supplies a shorter title
for citations. For example, replacing
`label={CMS}` with `shorttitle={Chicago}` gives `(Chicago 2003)`
and `[Chi03]` for this manual.

== Continuous numbering
<sec:continuous-numbering>

To number several bibliographies consecutively in a CV, put the lists
in the same refsection. Here `eval-mode: none` keeps titles from the
#bibtex file as plain text.

#zebraw(lang: false,
```typ
#let cv = numeric-style(reference: (eval-mode: none))
#refsection(style: cv)[
  #print-bibliography(show-all: true,
    filter: r => r.entry_type == "article")
  #print-bibliography(show-all: true, resume-after: auto,
    filter: r => r.entry_type == "inproceedings")
]
```)

If the articles end at `[7]`, the first conference paper gets `[8]`.
An entry with a shorthand such as `[CMS]` uses no number. To start
at `[8]` regardless of the previous list, pass `resume-after: 7`.
]

== Highlighting references
<sec:highlighting>

#llm-content[
Pass `highlight` to `print-bibliography` to change the appearance of an
entry, including its label. The function receives the rendered content
and the reference dictionary. For example, to mark papers whose
`keywords` contain “highlight”:

#zebraw(lang: false,
```typ
#print-bibliography(
  highlight: (rendered, reference) => {
    if "highlight" in reference.fields.at("keywords", default: "") {
      [#text(size: 8pt)[#emoji.star.box] #rendered]
    } else { rendered }
  },
)
```)
]

This will place a marker before each reference with the "highlight" keyword, and will leave
all other references unchanged.

#figure(
  manual.preview[
    #set align(left)
    #refsection(style: authoryear-style())[
      #hide[
        ... some text here ... #cite("bender20:_climb_nlu")
      ]
      #v(-2em)

      #print-bibliography(
       title: none,
       highlight: (rendered, reference) => {
         if "highlight" in reference.fields.at("keywords", default: "") {
           [#text(size: 8pt)[#emoji.star.box] #rendered]
         } else { rendered }
       },
      )

    ]
  ],
  placement: top,
  caption: [Highlighting a reference.]
) <fig:highlighting>



== Customizing date formatting

#llm-content[
To cite a reprint by both its original and its publication year, put the
first date in `origdate` and the second in `date`. The following formatter
prints both dates together. It leaves all other dates to
`default-format-date`. Pass the same function to the citation and
reference styles to keep the two dates in agreement.

#zebraw(lang: false,
```typ
#let both(date, ref, field, options) = {
  let pub = default-format-date(date, ref, field, options)
  let orig = ref.parsed.at("origdate", default: none)
  if field == "date" and orig != none and pub != none {
    default-format-date(orig, ref, "origdate", options) + "/" + pub
  } else { pub }
}

#let style = authoryear-style(
  citation: (format-date: both,),
  reference: (format-date: both,),
)
```)

With this style and the entry below, `#citet("LynchTwinPeaks1990")` gives “Lynch and Frost
(1991/2018)”. The bibliography also shows “1991/2018”.


#zebraw(lang: false,
```bibtex
@Misc{LynchTwinPeaks1990,
  author       = {Lynch, David and Frost, Mark},
  date         = {2018},
  title        = {Twin Peaks},
  howpublished = {DVD},
  location     = {Warszawa},
  organization = {Imperial CinePix},
  origdate     = {1991},
}
```
)



For other date formats, see @sec:dates and the examples in @sec:date-helpers.
]


#show heading.where(level: 3): it => {
  set text(fill: darkblue)
  block({
    place(dx: -1.5em)[>>]
    it
  })
}


= Caveats

#v(-1em)
== Special characters in #bibtex fields

By default, #pergamon evaluates the title of a #bibtex entry
as Typst code, using Typst's #link("https://typst.app/docs/reference/foundations/eval/")[eval]
function. This is controlled by the `eval-mode` parameter of
`format-reference`, the default reference style; see @sec:package:builtin-reference
for details.

This can have unexpected consequences. For instance, consider
references whose
titles have single quotes that are suitable for LaTeX, such as
"#raw("Towards a new `aesthetic from below'")".
#pergamon calls `eval` to evaluate the title as Typst markup,
but will choke on the backtick, which it interprets as opening
a `raw` element.

To handle such cases, you will need to either modify the #bibtex
entry so it avoids special characters that Typst interprets as markup,
or you can pass `eval-mode: none` to avoid calling `eval` on titles.

== Layout iterations

In the simplest case, #pergamon requires three iterations of the Typst layout algorithm
to converge. First, the cited references in each refsection are collected in a state; second,
the bibliography for the refsection is rendered and citation labels are assigned to each
reference; third, the citations in the running text are rendered correctly based on these labels.

The number of layout iterations is increased to four if you use the `resume-after: auto` feature
in the numeric citation style. This feature requires an accurate count of the
references in the first bibliography in order to determine the numbering of the second bibliography.
Thus, the labels in the second bibliography only stabilize in layout iteration 3, and the citations
to these references only stabilize in iteration 4. Be aware that the use of this feature increases
the iteration count by one.

Furthermore, the number of layout iterations can occasionally grow to four if a reference in the
bibliography occurs close to a page break. Because the exact rendering of a citation into a string changes
across layout iterations 1--3, the bibliography itself may shift up or down by a few lines. When this
pushes the reference across a page break, Typst needs another layout iteration to stabilize the page
number for its label. This increase in iterations should not be cumulative with the resume-after increase;
both together should still be done in four iterations.


= Data model

#bibtypst makes a number of assumptions on the contents of the #bibtex entries.
These are typically consistent with those that #biblatex makes (see Chapter 2 "Database Guide"
in the #biblatex documentation), but some of them are worth discussing.

== Reference dictionaries
<sec:reference>

#llm-content[
Each bibliography entry has a _reference dictionary_. Use `entry_key` to
identify the work and `entry_type` to tell, for example, a book from an
article. @fig:reference-dict shows the same paper as @sec:example.

- `fields` holds the text of the #bibtex fields, including any custom
  fields. For example, `reference.fields.author` is the string
  “Emily M. Bender and Alexander Koller”.
- `parsed` gives you the parts of a name or date. For example,
  `reference.parsed.author.first().family` is “Bender” and
  `reference.parsed.date.start.year` is the number 2020.
- `derived` holds values that #pergamon computes. For instance,
  `reference.derived.index` is the entry’s position in the sorted list,
  counting from zero. The first entry in this example has index 0.
- `style` holds the data the citation style needs to print the label.
  For example, the author-year style stores “Bender and Koller” in
  `reference.style.left_label`. A different style may use different keys.

In a reference formatter, use `(pergamon-dev.printfield)(reference, "author", options)`
to apply the user’s name format and field suppression settings.
]


#llm-content[
#figure(
zebraw(lang: false,
```json
(
  entry_type: "inproceedings",
  entry_key: "bender20:_climb_nlu",
  fields: (
    author: "Emily M. Bender and Alexander Koller",
    award: "Best theme paper",
    booktitle: "Proceedings of the 58th Annual Meeting of the Association
                for Computational Linguistics (ACL)",
    doi: "10.18653/v1/2020.acl-main.463",
    keywords: "highlight",
    title: "Climbing towards NLU: On Meaning, Form, and Understanding
            in the Age of Data",
    year: "2020",
  ),
  parsed: (
    author: (
      (given: "Emily M.", family: "Bender", prefix: "", suffix: ""),
      (given: "Alexander", family: "Koller", prefix: "", suffix: ""),
    ),
    date: (
      kind: "at",
      uncertain: false,
      approximate: false,
      start: (year: 2020),
    ),
  ),
  derived: (
    index: 0,
    labelname: (value: (/* parsed author names */), source: "author"),
    labeltitle: (value: "Climbing towards NLU: On Meaning, Form, and
                        Understanding in the Age of Data", source: "title"),
    sorting: (
      by_name_field: (author: "Bender,Emily M. Koller,Alexander"),
      name_key: "Bender,Emily M. Koller,Alexander",
    ),
    label_key: "Bender and Koller 2020",
  ),
  style: (
    left_label: "Bender and Koller",
    label_date: "2020",
    extradate: none,
  ),
)
```),
placement: top,
caption: [Example of an augmented reference dictionary.])
<fig:reference-dict>
]

== Dates
<sec:dates>

Dates can occur in a number of places in the #bibtex entry. The most important one
is the publication date of the reference. #pergamon uses the parsed date information
that #link("https://typst.app/universe/package/citegeist/")[citegeist] exposes from
the Typst #link("https://github.com/typst/biblatex")[biblatex] crate, which parses #biblatex date fields almost perfectly.

#llm-content[
Parsed dates are available in the `parsed` part of the
#link(<sec:reference>)[reference dictionary] (see @fig:reference-dict). The
standard keys are `date`, `eventdate`, `origdate`, and `urldate`, when the
corresponding fields are defined. The original strings remain available under
the same keys in `fields`.
]

A parsed date contains a `kind` field (`"at"`, `"before"`, `"after"`, or `"between"`),
boolean `uncertain` and `approximate` markers, and `start` and/or `end` datetime
dictionaries. A datetime always has a `year` and may also contain `month`, `day`,
and `time`; years may be negative.

Date formatting in references is customized through the `format-date` argument
of `format-reference`. The _authoryear_ citation style also offers a `format-date`
argument; these should usually receive the same date formatting function for consistency.

#llm-content[
For a date such as `2024-03-14`, the default formatter prints
“14 March 2024” for `date`, `eventdate`, and `origdate`, and “2024-03-14”
for `urldate`. To change just the calendar format or just one part of a
range, see @sec:date-helpers.
]

== Names
<sec:names>

Names (for `author`, `editor`, `translator`, etc.) are parsed by Citegeist and represented as dictionaries in #pergamon (cf. @fig:reference-dict). A name dictionary always contains the keys `given`, `family`, `prefix` (e.g. "von"), and `suffix` (e.g. "Jr."); some of these may be the empty string. If defined in the Bibtex entry, the dictionary may also contain the keys `given-initials` and `prefix-initials`, which abbreviate the given names ("Jean Pierre Simon" to "JPS") and the prefix ("de la" to "d"), respectively.

You can control how names are typeset in the bibliography using the `name-format` parameter in `format-reference`. For instance, the name format "`{given} {prefix} {family}`" typesets Arnold van Gennep as "Arnold van Gennep"; with "`{prefix} {family}, {given}`", he will be printed as "van Gennep, Arnold". This means that `format-reference` ignores the #biblatex `useprefix` field in the bib entry -- if a prefix exists and it occurs in the `name-format`, it will be printed in the bibliography.

By contrast, _citation_ styles are sensitive to the `useprefix` field. In the _authoryear_ style, the citation will be to "(van Gennep, 1909)" if `useprefix` is true in the Bibtex entry, and to "(Gennep, 1909)" if it isn't. Similarly, in the _alphabetic_ citation style, `useprefix` controls whether the prefix abbreviation is included in the label string ("dSau" vs. "Sau" for de Saussure).
The alphabetic style also prefers to show the `prefix-initials` if they are defined, falling back to the first character of the prefix if they are not. Note that `useprefix` is a part of the #biblatex name specification in the bib entry, not a Pergamon option.


Bibliography sorting is controlled by the `sorting` argument of `print-bibliography`, using a compact string inspired by #biblatex sorting templates. The sorting key `n` sorts by name.
By default, `n` ignores prefixes, so `van Gennep` sorts under `Gennep`. Pass `use-prefix-in-sorting: true` to `print-bibliography` to sort him under `van Gennep` instead.




= Detailed documentation
<sec:package-doc>

Let's now go through the detailed documentation of all the functions and data structures
that #bibtypst exposes to you.

== Main functions
<sec:package:main>

These are functions implementing the base functionality of #bibtypst, such as `cite` and `print-bibliography`.

#v(1em)
#let docs = tidy.parse-module(read("src/bibtypst.typ"), scope: scope)
#manual.reference(
  docs,
  break-param-descriptions: true,
  show-outline: false,
  // scope: (:) // (bibtypst: "X")
)


== Builtin reference style
<sec:package:builtin-reference>

Here we explain the builtin reference style.
#v(1em)

#let style-docs = tidy.parse-module(read("src/reference-styles.typ"), scope: scope)
#manual.reference(style-docs, show-outline: false, break-param-descriptions: true)


== Builtin citation styles
<sec:package:builtin-citation>

Here we explain the builtin citation styles.
#v(1em)

#let style-docs = tidy.parse-module(read("src/citation-styles.typ"), scope: scope)
#manual.reference(style-docs, show-outline: false, break-param-descriptions: true)


== Style bundles
<sec:package:style-bundles>

The following functions construct style bundles and provide the
 three builtin style bundles.
#v(1em)

#let x = tidy.parse-module(read("src/style-bundles.typ"), scope: scope)
#manual.reference(x, show-outline: false)


== Utility functions
<sec:package:utility>

The following functions may be helpful in the advanced usage and customization of #bibtypst.
You might also look at the functions that #link("https://github.com/alexanderkoller/pergamon/blob/main/lib.typ")[lib.typ] exports under `pergamon-dev`; these will potentially all be useful
in customizing or defining styles.

#let x = tidy.parse-module(read("src/bib-util.typ"), scope: scope)
#manual.reference(x, show-outline: false)

#let x = tidy.parse-module(read("src/names.typ"), scope: scope)
#manual.reference(x, show-outline: false)

#let x = tidy.parse-module(read("src/bibstrings.typ"), scope: scope)
#manual.reference(x, show-outline: false)


#llm-content[
== Date formatting helpers
<sec:date-helpers>

Inside your `format-date` function, use `default-format-date` to format
a complete parsed date. If you only need one part, choose the helper
that handles it. The examples below use the `options` argument passed to
your function, with the default English month names.
]

#let x = tidy.parse-module(read("src/dates.typ"), scope: scope)
#manual.reference(x, show-outline: false)

= Differences from #biblatex

I call #pergamon "#biblatex _inspired_" because #biblatex is a huge library, and I will probably never
manage to achieve full feature parity with #biblatex. Nonetheless, #pergamon covers a large part of the
functionality and configurability of #biblatex, and the feature gap closes with each release.

To get a sense of where we stand with respect to supporting #biblatex features, you can have a look
at #link("https://github.com/alexanderkoller/pergamon/blob/main/examples/biblatex-stresstest.typ")[biblatex-stresstest.typ].
It renders the #link("https://github.com/plk/biblatex/blob/dev/bibtex/bib/biblatex/biblatex-examples.bib")[biblatex-examples.bib]
from the official #biblatex Github repository, augmented with examples for a few additional entry types.
You can compare:

- #link("https://github.com/alexanderkoller/pergamon/blob/main/examples/biblatex-stresstest.pdf")[biblatex-stresstest.pdf], the
  result of compiling biblatex-stresstest.typ with Typst (i.e. the bibliography as rendered by #pergamon);
- #link("https://github.com/alexanderkoller/pergamon/blob/main/examples/stresstest-compiled-with-biblatex.pdf")[stresstest-compiled-with-biblatex.pdf],
  the result of rendering the same bibliography with #biblatex (using #link("https://github.com/alexanderkoller/pergamon/blob/main/biblatex-playground/stresstest-compiled-with-biblatex.tex")[this tex file]).

#llm-content[
Compile the example from the repository root with
`typst compile --root . examples/biblatex-stresstest.typ`.
]


// #v(-1em)
== String declarations in #bibtex files

#pergamon supports `@string` declarations in #bibtex files, but it requires that you use
a slightly different syntax than in standard #biblatex.

In #biblatex, you declare strings as follows:

#zebraw(lang: false,
```bibtex
@string{anch-ie = {Angew.~Chem. Int.~Ed.}}
@string{cup     = {Cambridge University Press}}
@string{dtv     = {Deutscher Taschenbuch-Verlag}}
```
)

By contrast, declare them as follows in #pergamon:

#zebraw(lang: false,
```bibtex
@string{
  anch-ie = {Angew.~Chem. Int.~Ed.},
  cup     = {Cambridge University Press},
  dtv     = {Deutscher Taschenbuch-Verlag},
}
```)

This is because #pergamon uses the #link("https://github.com/typst/biblatex")[Typst Biblatex crate]
to parse #bibtex files, and that crate requires the syntax variant.



== Known limitations

- #pergamon supports the `author`, `editor`, and `translator` fields, but there is currently
  no support for `editora` and similar fields (#issue(104)). Furthermore, when the same
  person has multiple roles, these are printed separately and not aggregated (#issue(103)).
#llm-content[
- A `manual` can have just a title. A `book` or `misc` also needs an
  author, editor, or translator, even if you supply a `shorthand`.
- You can translate the month names by passing, for example,
  `bibstring: (march: "März")` to `format-reference`. The date
  `2024-03-14` then appears as “14 März 2024”. The default formatter
  still uses English for `before`, `after`, `ca.`, and `BCE`. For example,
  `2024~` still appears as “ca. 2024”.
]
- `set`, `related`, and `pageref` are not yet supported.

#llm-content[
= Migrating to 0.9.0
<sec:migration>

If you use `#refsection(style: numeric-style())` or another built-in
bundle, you can keep that call. Update the version in your import to
`0.9.0`. If you supply your own functions, check the following changes.

== Combining styles

Pass the citation style and the reference style together to `refsection`.
For example, if you previously passed `format-citation` to `refsection`
and `label-generator` to `print-bibliography`, replace those calls with:

#zebraw(lang: false,
```typ
#refsection(style: (
  citation-style: format-citation-numeric(),
  reference-style: format-reference(),
))[
  #cite("bender20:_climb_nlu")
  #print-bibliography()
]
```)

For a custom bundle, put `format-citation`, `reference-label`, and the
label generator inside `citation-style`. The numeric style supplies
`global-label-generator` so it can skip shorthands when numbering entries.
See #link(<sec:generators>)[Choosing a label generator] for both signatures.

== Formatting bibliography entries

- Change a reference style that took `(index, reference)` to take just
  `reference`. Read `reference.derived.index` when you need the index.
  Return the entry text as inline content. The citation style supplies
  the label separately.
- Move `highlight` from `format-reference` to `print-bibliography` and
  drop its third argument. See @sec:highlighting.
- Replace `grid-style` with `spacing`, `label-width`, and `label-sep`
  on `print-bibliography`. Each entry is now a paragraph.

== Reading fields and formatting names

- Change `reference.fields.parsed-author` to `reference.parsed.author`
  and `reference.fields.parsed-date` to `reference.parsed.date`.
  See @sec:reference for a complete entry.
- Use `reference.derived.extradate` for the number that distinguishes
  works with the same label. The data returned by your label generator
  is now in `reference.style`.
- For a single name, replace `format-name(name, format: "{family}")`
  with `format-name-formatstr(name, format: "{family}")`.
  For a list of names, prepare the format once with `parse-name-format`
  and pass it to `format-name` as shown in @sec:package:utility.
]

= Changelog

==== Changes in 0.9.0 (unreleased)
#llm-content[
Version 0.9.0 introduces breaking changes. Follow the
#link(<sec:migration>)[migration guide] to update your styles and documents.

- Style bundles now keep all citation functions together. Bibliography
  entries are paragraphs, with separate controls for labels and spacing.
- Citation styles support shorthands, abbreviated names and title-based
  labels for anonymous works. Numeric citations skip shorthands when
  assigning numbers. See @sec:shorthands.
- Citegeist 0.4.0 supplies parsed names and dates. Name formats support
  prefixes, suffixes and initials. You can customize date ranges, uncertain
  and approximate dates, BCE years and original publication dates
  (thanks to ironupiwada for the suggestion).
- Entries can inherit fields through `crossref` and `xdata`. Citing enough
  children includes the parent of a `crossref` or `xref` in the bibliography.
- You can choose how to handle duplicate bibliography keys and undefined
  citations (thanks to navdeeprana, augustebaum and Nasenbaer39).
- Other improvements and bug fixes address reports by mo-mit, cuzbog and maxnoe.
]

==== Changes in 0.8.0 (2026-03-29)
- Introduced style bundles.
- Words that appear after periods are now systematically uppercased, fixing the most glaringly incorrect visual mistake.
- Leading and trailing whitespace in Bibtex fields is now trimmed.
- In the _alphabetic_ style, author names with non-ASCII first characters are now treated correctly (thanks to prawin12345 for the pull request).
- In the _authoryear_ style, subsequent citations with the same authors can now be automatically merged (thanks to zouharvi for the suggestion).
- Bumped citegeist dependency to 0.2.2.

==== Changes in 0.7.2 (2026-01-26)
- Added support for refsection-local bibliographies.
- Improved robustness in Bibtex processing.

==== Changes in 0.7.1 (2026-01-22)
- Added elementary support for HTML export.
- Bumped to citegeist 0.2.1, which parses Bibtex more robustly and has improved error reporting (thanks to Y.D.X. for the pull request).
- Added the ability to define categories (thanks to maxnoe for the suggestion).
- Added minalphanames option to the _alphabetic_ citation style (thanks to DorianRudolph for the pull request).

==== Changes in 0.7.0 (2025-12-31)
- Revamped the way in which references are collected in each refsection (thanks to bluss and SillyFreak for technical advice).
- Dropped support for `count-bib-entries`, which is no longer needed.
- The _numeric_ style now supports custom citation labels (thanks to andreas-bulling for the suggestion).
- The _numeric_ style now supports a compact form (thanks to thvdburgt for the suggestion).
- The `print-bibliography` function can now print the references in reverse order (thanks to andreas-bulling for the suggestion).
- Fixed a number of bugs (thanks to ironupiwada, zouharvi).
- Fixed some bugs in the documentation (thanks to thvdburgt).

==== Changes in 0.6.0 (2025-12-06)
- Reduced the number of iterations until layout convergence from five to three.
- Added the `resume-after: auto` parameter to support continuous numbering of references across bibliographies.
- Fixed a number of bugs.

==== Changes in 0.5.0 (2025-10-31)
- Implemented the complete set of entry types in Biblatex.
- Languages and countries are now rendered correctly through bibstrings.
- Introduced the `format-function` argument, which allows flexible control
  over how #pergamon formats larger blocks of references. This permits
  far-reaching modifications of the standard reference style, without
  having to reimplement the style from scratch.
- Greatly improved support for contributors who are not the author.
  For instance, books that have only an editor and not an author are now
  rendered correctly.
- Added an option to choose between long and short bibstrings.
- Fixed a number of bugs.

==== Changes in 0.4.0 (2025-10-13)
- Introduced the `format-field` argument, which allows flexible control
  over how #pergamon formats individual #bibtex fields in the reference.
- Added the `minnames` and `maxnames` arguments to `format-reference`
  and `format-citation-authoryear`, replicating the #biblatex options.
- More flexible control over the bibstring table.
- Cleaned up the formatting of titles that permit subtitles.

==== Changes in v0.3.2 (2025-10-02)

- Fixed a number of bugs.
- Added the `print-identifiers` parameter to `format-reference`.

==== Changes in v0.3.1 (2025-09-22)

- Fixed a number of bugs.
- Can now specify different name formats for authors, editors, etc.
- Can now specify prefixes and suffixes in authoryear citations.
- Citing a nonexistent reference key now displays a warning.

==== Changes in v0.3.0

- Author names are now parsed as in #biblatex, using the parser of the #link("https://crates.io/crates/biblatex")[biblatex crate].
- Added an `eval-scope` argument to `format-reference` and dropped the `eval-mode`
  parameter from `print-bibliography`. It is now specified directly on `format-reference`.
- Added `name` and `year` citation forms.
- `print-bibliography` now has a `resume-after` parameter.
- More correct date handling: months can now be suppressed in the bibliography, and the `d` sorting specifier works correctly.

==== Changes in v0.2.0

- Aggregated citation commands: `#cite("key1", "key2", ...)`.
- Support for `date` and `month` fields (thanks to ironupiwada for contributing code).
- Added `source-id` parameter to `add-bib-resource`.
- The `suppress-fields` option in `format-reference` can now be defined per entry type.
- Default style avoids printing two punctuation symbols in a row.
- Defining multiple references with the same key is now an error.
