#import "@preview/tidy:0.4.3"
#import "@preview/datify:0.1.4": custom-date-format
#import "@preview/zebraw:0.5.5": *
#import "lib.typ": * // current version of Pergamon
#let dev = pergamon-dev
#import "web/manual.typ" as manual
#let zebraw = manual.listing.with(zebraw)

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

#let llm-content(x) = context if sys.inputs.at("review", default: "") == "pdf" { x } else {
  let marker = [*LLM GENERATED SECTION FOLLOWS*]
  if target() == "html" {
    html.elem("div", attrs: (class: "llm-content"), {
      html.elem("div", attrs: (class: "llm-marker"), marker)
      parbreak()
      x
    })
  } else {
    text(fill: red, marker)
    parbreak()
    x
  }
}

#let example-import = if development { "lib.typ" } else { "@preview/pergamon:" + version }
#let example-bib = "@" + read("bibs/bibliography.bib").split(regex("(?m)^@")).find(
  entry => lower(entry).starts-with("inproceedings{bender20:_climb_nlu,")
).trim()
#let article-bib = ```bibtex
@article{atlas,
  author = {Mira Bell}, year = {2022},
  title = {Reading the city}, journal = {Urban Studies},
  volume = {18}, number = {2}, pages = {41--58}
}
```
#let book-bib = ```bibtex
@book{maps,
  author = {Kai Chen}, year = {2018},
  title = {Maps of Memory}, publisher = {Meridian Press}
}
```
#let collection-bib = (example-bib, article-bib.text, book-bib.text).join("\n\n")
#let example = manual.example.with(zebraw, example-import, example-bib)

// Tidy prefixes function labels with the module name (empty here) and appends ().
#let scope = (
  "api-link": (name, body) => link(label("-" + name + "()"), body),
  "example": example,
  "llm-content": llm-content,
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

I have used #pergamon for a number of nontrivial bibliographic scenarios,
including a 400-page project proposal with 1600 citations to 1100 references spread over 16 bibliographies.
I think it is fair to say that #pergamon is battle-tested.
Nonetheless, I #link("https://github.com/alexanderkoller/pergamon/issues")[welcome your bug reports and feature requests]. #biblatex is a
very complex library to replicate, and I would like to prioritize features that
people actually care about.

#link("https://en.wikipedia.org/wiki/Pergamon")[Pergamon] was an ancient Greek city state in Asia Minor.
Its library was second only to the Library of Alexandria around 200 BC.

= Example
<sec:example>

The following piece of code typesets a bibliography using #bibtypst.
(You can try out a more complex example yourself: download #link("https://github.com/alexanderkoller/pergamon/blob/main/example.typ")[example.typ from Github]\;
see also #link("https://github.com/alexanderkoller/pergamon/blob/main/example.pdf")[the generated PDF].)


#import "lib.typ" as example-lib
#let example-scope = dictionary(example-lib) + (
  print-bibliography: print-bibliography.with(outlined: false),
)
#let example-body = "#refsection(style: numeric-style())[
  ... some text here ...
  #cite(\"bender20:_climb_nlu\")

  #print-bibliography()
]"
#let example-raw = "#import \"" + example-import + "\": *\n\n#add-bib-resource(read(\"bibliography.bib\"))\n\n" + example-body

#example(raw(example-raw, lang: "typ", block: true))




#figure(
  manual.preview[
    #set align(left)

    #eval(example-body, mode: "markup", scope: example-scope)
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

There are two fundamental ways in which a style can be specified in Pergamon. The first is through a style bundle, as shown in the example in @sec:example: You pass a style bundle to the refsection’s style argument; the citations within this refsection then use this bundle’s citation style, and all calls to `print-bibliography` in the refsection use the bundle’s reference style. This should be sufficient for most uses of Pergamon.

Alternatively, you can specify the citation and reference styles separately:

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

// begin
#refsection(format-citation: format-citation-numeric())[
  ... some text here ... #cite("bender20:_climb_nlu")
  #print-bibliography(format-reference: format-reference())
]
// end
```)

This will generate the same output as the original example (as in @fig:example-output); the code is more complicated, but makes the different components of the style bundle visible. Notice that the `refsection` is only passed a citation style. The `print-bibliography` function is passed a reference style in the format-reference argument. Make sure the refsection specifies a `style` or a `format-citation`, but not both.

== Builtin reference style
<sec:builtin-reference>

The builtin reference style is defined by the `format-reference` function. This reference style aims to replicate
the default style of #biblatex.

The builtin reference style can currently render all #biblatex entry types (article, inproceedings, etc.) except for `set`.
These are explained in more detail in Section 2.1.1 of the #link("https://ctan.org/pkg/biblatex")[#biblatex documentation].
Entry type aliases are resolved as in #biblatex (e.g. `software` to `misc`).


#let example-reference = ```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#refsection(style: numeric-style())[
  #cite("bender20:_climb_nlu")

  // begin
  #print-bibliography(
    format-reference: format-reference(
      print-date-after-authors: true,
      format-quotes: it => it
    ),
  )
  // end
]
```

#figure(
  manual.preview[
    #set align(left)
    #refsection(style: numeric-style())[
      ... some text here ... #cite("bender20:_climb_nlu")
      #v(-1em)

      #eval(manual.split-example(example-reference.text).excerpt, mode: "markup", scope: example-scope)
    ]
  ],
  placement: top,
  caption: [Bibliography with the configuration of @sec:builtin-reference.]
) <fig:modified-example-output>

The builtin `format-reference` function can be customized by passing arguments to it.
These arguments are explained in detail in @sec:package:builtin-reference. As one example,
the following arguments will change the output of the example above to look like in @fig:modified-example-output:

#example(example-reference)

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


The difference between the three builtin citation styles is illustrated in @fig:example-output (numeric), @fig:example-alphabetic (alphabetic), and @fig:example-authoryear (authoryear). _Numeric_ and _alphabetic_ both create a label for each bibliography entry;
in the case of _numeric_, the label is the position in the bibliography, and in the case of _alphabetic_, it is a unique string consisting of the first characters of the author names and the year. In both cases, these labels are displayed next to the references and also used as the string to which `#cite(key)` expands. By contrast, _authoryear_ does not display any labels next to the references; it expands `#cite(key)` to a string consisting of the last names of the authors and the year.

To change how a citation looks, pass the options listed in
@sec:package:builtin-citation to the bundle’s `citation` argument.
For example, this style prints “Bender and Koller `[2020]`” for a textual citation.

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

// begin
#let style = authoryear-style(
  citation: (format-parens: nn(it => [[#it]])),
)
// end

#refsection(style: style)[
  #citet("bender20:_climb_nlu")

  #print-bibliography()
]
```)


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

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#refsection(style: authoryear-style())[
  // begin
  #cite("bender20:_climb_nlu", form: "t")
  // end

  #print-bibliography()
]
```)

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

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#refsection(style: authoryear-style())[
  // begin
  #cite("bender20:_climb_nlu", prefix: "see", suffix: "p. 3")
  // end

  #print-bibliography()
]
```)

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



#let example-acl = ```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#refsection(style: authoryear-style())[
  #cite("bender20:_climb_nlu")

  // begin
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
  // end
]
```

#figure(
  manual.preview[
    #set align(left)
    #refsection(style: authoryear-style())[
      ... some text here ... #cite("bender20:_climb_nlu")
      #v(-1em)

      #eval(manual.split-example(example-acl.text).excerpt, mode: "markup", scope: example-scope)
    ]
  ],
  placement: top,
  caption: [Bibliography with modified format-functions.]
) <fig:example-acl>


An example is shown in @fig:example-acl; this reference style replicates that of the #link("https://www.aclweb.org/portal/acl")[ACL conferences],
which typesets the year after the author, separated by periods. To achieve this format, you can override the formatting function `maybe-with-date`
as shown below:

#example(example-acl)

This is actually one of the more complex formatting functions. Like all formatting functions, it takes the `reference` and the usual
`options` as argument. However, most other formatting functions just return some Typst content. By contrast, the drivers for the
entry types call `maybe-with-date` as a function that takes the rendered author name as input and returns content. By default,
`maybe-with-date` attaches the year and extradate to the author name, separated by parentheses, if the option `print-date-after-authors`
is specified. The code above replaces this default implementation of `maybe-with-date` with a function that takes the author name as
argument and attaches the date and extradate with a period. The drivers for the entry types will now call this function instead of
the default one.

The formatting functions that can be overridden are exactly those that start with `with-default` in #link("https://github.com/alexanderkoller/pergamon/blob/main/src/reference-styles.typ")[reference-styles.typ]. That file will also give you hints on which formatting function you have to override for the effect you want.

Importing `*` from #pergamon makes the dictionary `pergamon-dev` available.
For example, the code above uses `pergamon-dev.date-with-extradate`.
The date helpers in @sec:date-helpers are available both by name
and through this dictionary. You can call `default-format-date` directly
or select the same function as `pergamon-dev.default-format-date`.

== Implementing your own styles from scratch
<sec:custom-styles>

If the customization options of the `format-functions` parameter are not enough for you,
you can also define your own #bibtypst style
-- either a reference style or a citation style or both. It is recommended to look at the
default styles in #link("https://github.com/alexanderkoller/pergamon/blob/main/src/citation-styles.typ")[citation-styles.typ]
and #link("https://github.com/alexanderkoller/pergamon/blob/main/src/reference-styles.typ")[reference-styles.typ]
 to get a clearer picture.

A _reference style_ is a function that takes a reference dictionary
(@sec:reference) and returns the text of one bibliography entry. For
example, `ref => ref.fields.title` prints only the title.

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

// begin
#refsection(format-citation: format-citation-numeric())[
  #print-bibliography(
    format-reference: ref => ref.fields.title,
    show-all: true
  )
]
// end
```)

A _citation style_ is a dictionary of three functions. Consider how the
_alphabetic_ style cites the paper by Bender and Koller in @fig:example-alphabetic.

- The _label generator_ combines the initials of the family names with
  the last two digits of the year to produce `BK20`. Both functions below
  can retrieve this label from `reference.style`.

- The _reference labeler_ (`reference-label`) takes the zero-based
  bibliography position and the reference dictionary. It returns the
  content to print beside the entry in the bibliography. The _alphabetic_
  style puts the label in square brackets, giving `[BK20]`. The
  _authoryear_ style returns `none`, leaving the entry unlabelled.

- The _citation formatter_ (`format-citation`) typesets the citation in
  the running text. It receives an array with one _citation specification_
  per key (see below), in the order you passed the keys to `cite`. Its other arguments
  are the citation form and a dictionary of options (see @sec:builtin-citation-styles).
  For the same paper, the _alphabetic_ style prints `[BK20]` for `cite`
  and `BK20` for `citen`.


=== Label generators
<sec:generators>

Label generators come in two flavors: local and global. Global label generators are more flexible; local generators are still supported for backward compatibility. A citation style must supply exactly one of them.

- A `label-generator` entry of the citation-style dictionary is a function with parameters `(index, reference)` that takes the zero-based bibliography
  position and a reference dictionary. It returns a pair
  `(style-data, label-key)`. The first element is the dictionary stored
  in `reference.style`. The second is a string that #pergamon uses to
  sort by label and to recognize identical labels. For the paper above,
  the _alphabetic_ style returns `((label: "BK20"), "BK20")`.

- A `global-label-generator` entry is a function with parameters `(start-index, references)` that takes a starting
  index and an array of all the selected references at once.
  It returns a pair
  `(labels, next-index)`. The array `labels` contains one
  `(style-data, label-key)` pair per reference, in the same order.
  `next-index` is the starting index for a subsequent bibliography
  with `resume-after: auto`.

The _alphabetic_ and _authoryear_ styles use `label-generator`.
The _numeric_ style uses a `global-label-generator`, which addresses the following challenge.
_Numeric_ assigns labels `[1]`, `[2]`, and so on. With `resume-after: auto`, the next bibliography
will continue counting after the last label of the preceding bibliography. However,
suppose the middle work in a list of three has the fixed
abbreviation `shorthand={CMS}` (@sec:shorthands). The _numeric_ style
assigns `[1]`, `[CMS]`, `[2]`. In this case, `global-label-generator` can return `3`
as `next-index`, ensuring smooth counting. A regular `label-generator` would lose track
of the labels in one way or another.

#pergamon calls the generator once before sorting to obtain the label
keys. For works with the same key, it assigns `reference.derived.extradate`
in sorted order (0 for “a”, 1 for “b”, and so on). For example, two
papers with the label `BK20` then appear as `[BK20a]` and `[BK20b]`.
The generator runs again in sorted order with the same starting index.
Only this second call determines where numbering continues.

=== Citation specifications

A citation specification tells the formatter what #pergamon knows about
one cited work. It can take three forms.

- If the bibliography entry is available, the formatter receives a pair
  `(target, data)`. Use `link(label(target), ...)` to link to the entry.
  The dictionary `data` contains the citation key (`data.key`), the entry's
  position (`data.index`) and the reference dictionary (`data.reference`).
  In the example above, `data.reference.style.label` is `"BK20"`.
- If the key is known but the entry is still pending, #pergamon passes
  #box[`(kind: "pending-citation", key: key)`]. This can happen on the
  first layout pass, before Typst has typeset the bibliography.
- If the key is absent from the loaded bibliography, #pergamon passes
  just the key as a string.



== Style bundles
<sec:style-bundles>

A _style bundle_ is a dictionary with two entries. Its `citation-style`
is the dictionary of three functions described in @sec:custom-styles.
Its `reference-style` is the function that typesets the body of each
bibliography entry.

Each of the three built-in bundles combines a different citation style
with the same reference style, `format-reference()`.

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

Use `reference` to customize the bibliography entries and `citation` to
customize the citations. For example, you can get the result in
@fig:modified-example-output by setting both reference options on the
bundle:

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

// begin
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
// end
```)


= Advanced usage

#v(-1em)
== Multiple refsections

A #bibtypst document consists of one or more refsections. Each refsection is a segment of the document
that shares a bibliography: #bibtypst collects all citations within each refsection and prints them in the
refsection's bibliography. This allows you to have multiple bibliographies per document, as in the well-known
#link("https://typst.app/universe/package/alexandria/")[Alexandria] package.

You can cite the same key in several refsections. #pergamon gives each
refsection its own identifier so each citation links to the entry in its
own bibliography. Thus, if you cite an undefined key `key`, Typst will complain about
an unresolved citation `key-ref1` or similar. Here, `ref1` is the identifier of the refsection in which the citation occurred.

You may use `print-bibliography` only inside a `refsection`. If your document has only a single
refsection, you can configure it through a document show rule, like this:

#example(```typ
#import "lib.typ": *

// begin
#show: refsection.with(style: numeric-style())

#add-bib-resource(read("bibliography.bib"))
#cite("bender20:_climb_nlu")
#print-bibliography()
// end
```)

You can use a different style in each refsection. If you omit the `style` or `format-citation` argument, `refsection` will reuse the style of the preceding refsection.

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

// begin
#refsection(style: numeric-style())[
  #cite("bender20:_climb_nlu")
  #print-bibliography()
]
#line(length: 100%)

#refsection(style: authoryear-style())[
  #cite("bender20:_climb_nlu")
  #print-bibliography()
]
#line(length: 100%)

#refsection()[
  #cite("bender20:_climb_nlu")
  #print-bibliography()
]
// end
```)


== Styling the bibliography

Each entry that is rendered in the bibliography is a regular Typst paragraph.
Use `set par` to style these paragraphs.

#llm-content[
#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#refsection(style: numeric-style())[
  #cite("bender20:_climb_nlu", "atlas", "maps")

  // begin
  #set par(hanging-indent: 1em, spacing: 0.5em)
  #print-bibliography()
  // end
]
```, bib: collection-bib)
]

For numbered or alphabetic entries, #pergamon reserves enough space for
the widest label. Use `label-width` to set a fixed width and `label-sep`
to change the gap between the label and the text.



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

#let example-author = ```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#let custom = (
  // begin
  format-reference(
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
  // end
)

#refsection(style: authoryear-style())[
  #print-bibliography(show-all: true, format-reference: custom)
]
```

#llm-content[
#example(example-author)
]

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
        format-reference: eval(manual.split-example(example-author.text).excerpt, scope: example-scope),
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

#llm-content[
#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#let custom = (
  // begin
  format-reference(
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
  // end
)

#refsection(style: authoryear-style())[
  #print-bibliography(show-all: true, format-reference: custom)
]
```, bib: article-bib)
]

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

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#refsection(style: authoryear-style())[
  // begin
  #print-bibliography(show-all: true, sorting: "nyt")
  // end
]
```, bib: collection-bib)

== Styling the citations
<sec:styling-citations>

Citations in #bibtypst are #link("https://typst.app/docs/reference/model/link/")[link] elements
that point to the location where the reference is typeset in the bibliography.
They can be styled using show rules. However, it is
not entirely trivial to distinguish a `link` element that represents a #bibtypst citation from
any other `link` element (referring e.g. to a website). #bibtypst therefore provides a function
 `if-citation` which will make this distinction for you. The following piece of code
typesets all #bibtypst citations in blue:

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

  // begin
  #show link: it => if-citation(it, value => {
    set text(fill: blue)
    it
  })
  // end

#refsection(style: authoryear-style())[
  #cite("bender20:_climb_nlu")

  #print-bibliography()
]
```)

The `value` argument contains metadata about the citation; `value.reference` is the
reference dictionary (see @sec:reference). You can use this information to style citations conditionally.
For instance, in order to typeset all citations to my own papers in green and all other
citations in blue, I could write:

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

// begin
#show link: it => if-citation(it, value => {
  if "Koller" in family-names(value.reference.parsed.author) {
    set text(fill: green)
    it
  } else {
    set text(fill: blue)
    it
}})
// end

#refsection(style: authoryear-style())[
  #cite("bender20:_climb_nlu") and #cite("maps")

  #print-bibliography()
]
```, bib: example-bib + "\n\n" + book-bib.text)


== Showing the entire bibliography

It is sometimes convenient to display the entire bibliography, and not just those
references that were actually cited in the current refsection. You can instruct
`print-bibliography` to do this using the `show-all` argument:

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#refsection(style: authoryear-style())[
  // begin
  #print-bibliography(
    format-reference: format-reference(),
    show-all: true
  )
  // end
]
```, bib: collection-bib)

To obtain finer control over the bibliography entries that are shown, you can
use the `filter` argument. This function receives a #link(<sec:reference>)[reference dictionary] as
its argument and returns `true` if this reference should be included in the bibliography
and `false` otherwise. For instance, the following call shows all journal articles
and nothing else:

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#refsection(style: authoryear-style())[
  // begin
  #print-bibliography(
    format-reference: format-reference(),
    show-all: true,
    filter: reference => reference.entry_type == "article"
  )
  // end
]
```, bib: collection-bib)


== Shorthands and other citation labels
<sec:shorthands>

To cite a work by a fixed abbreviation in all three styles, give it a
`shorthand` in your #bibtex file.

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#refsection(style: numeric-style())[
  #cite("cms")

  #print-bibliography()
]
```, show-bib: true, bib: ```bibtex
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

It is sometimes useful to have separate bibliographies for
journal articles, papers in conference proceedings, and so on. In this case, you might want to
use the _numeric_ citation style to number all your references, and you might want to continue
counting the papers across the different bibliographies; if you have seven journal papers, you
want the first conference paper to be "[8]". This is a frequent issue e.g. when you write a CV.

You can achieve this using the `resume-after` parameter of `print-bibliography`. If you pass the
number `7` for this parameter, the first entry in the bibliography will be labeled "[8]".

You can automatically continue numbering across multiple bibliographies by passing the `auto`
argument to the `resume-after` parameter. If you use `resume-after: auto` for the first bibliography
in a refsection, the numbering will start at 1. Each subsequent bibliography in the refsection then
determines the last number that was used in the previous bibliography and resumes numbering after that.

#example(```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

// begin
#let cv = numeric-style(reference: (eval-mode: none))
#refsection(style: cv)[
  #print-bibliography(title: [Journal articles],
    show-all: true,
    filter: r => r.entry_type == "article")
  #print-bibliography(title: [Conference papers],
    show-all: true,
    resume-after: auto,
    filter: r => r.entry_type == "inproceedings")
]
// end
```, bib: collection-bib)


Note that the use of `resume-after: auto` requires an additional iteration of the Typst layout algorithm
to converge. It might therefore slow down compilation a little and invite layout convergence issues.


== Highlighting references
<sec:highlighting>

#let example-highlight = ```typ
#import "lib.typ": *

#add-bib-resource(read("bibliography.bib"))

#refsection(style: authoryear-style())[
  #cite("bender20:_climb_nlu")

  // begin
  #let star = text(size: 1.25em, fill: rgb("#d48b00"))[#sym.star.filled]
  #print-bibliography(
    highlight: (rendered, reference) => {
      if "highlight" in reference.fields.at("keywords", default: "") {
        [#star #rendered]
      } else { rendered }
    },
  )
  // end
]
```


The function `print-bibliography` accepts a parameter `highlight`, which you
can use to highlight individual references in the bibliography. The
`highlight` function takes an argument `rendered`; this is a piece of content
representing the entire rendered bibliography entry, just before it is printed.
It also receives the corresponding reference dictionary.

For example, to mark papers whose
`keywords` contain “highlight”:

#example(example-highlight)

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

      #eval(manual.split-example(example-highlight.text).excerpt, mode: "markup", scope: example-scope + (
        print-bibliography: print-bibliography.with(title: none),
      ))
    ]
  ],
  placement: top,
  caption: [Highlighting a reference.]
) <fig:highlighting>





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

#pergamon internally represents each bibliography entry as a _reference dictionary_.
The example in @fig:reference-dict represents  the same paper as @sec:example.
The reference dictionary is obtained by parsing a #bibtex file using #link("https://typst.app/universe/package/citegeist/")[citegeist]
and then enriching it with some extra information from within #bibtypst.

The key `entry_key` uniquely identifies the work within its bibliography, and  `entry_type` specifies whether, for example, the work is a book or  an article.
The rest of the dictionary is split into sections:

- `fields` holds the text of the #bibtex fields, including any custom
  fields. For example, `reference.fields.author` is the string
  “Emily M. Bender and Alexander Koller”.
- `parsed` gives you the parts of a name or date. For example,
  `reference.parsed.author.first().family` is “Bender” and
  `reference.parsed.date.start.year` is the number 2020.
- `derived` holds values that #pergamon computes. For instance,
  `reference.derived.index` is the entry’s position in a bibliography,
  counting from zero. The first entry in a bibliography has index 0.
- `style` holds the data the citation style needs to print the label.
  For example, the author-year style stores “Bender and Koller” in
  `reference.style.left_label`. A different style may use different keys.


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
    labelname: (value: /* same as parsed.author */, source: "author"),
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


== Dates
<sec:dates>

Dates can occur in a number of places in the #bibtex entry. The most important one
is the publication date of the reference. #pergamon uses the parsed date information
that #link("https://typst.app/universe/package/citegeist/")[citegeist] exposes from
the Typst #link("https://github.com/typst/biblatex")[biblatex] crate, which parses #biblatex date fields almost perfectly. See Section 2.3.8 of the #link("https://mirrors.ctan.org/macros/latex/contrib/biblatex/doc/biblatex.pdf")[#biblatex manual] for details.

Parsed dates are available in the `parsed` part of the
#link(<sec:reference>)[reference dictionary] (see @fig:reference-dict). The
standard keys are `date`, `eventdate`, `origdate`, and `urldate`, when the
corresponding fields are defined. The original strings remain available under
the same keys in `fields`.

A parsed date contains a `kind` field (`"at"`, `"before"`, `"after"`, or `"between"`),
boolean `uncertain` and `approximate` markers, and `start` and/or `end` datetime
dictionaries. A datetime always has a `year` and may also contain `month`, `day`,
and `time`; years may be negative.

Date formatting in references is customized through the `format-date` argument
of `format-reference`. The _authoryear_ citation style also offers a `format-date`
argument; these should usually receive the same date formatting function for consistency.

// #llm-content[
// For a date such as `2024-03-14`, the default formatter prints
// “14 March 2024” for `date`, `eventdate`, and `origdate`, and “2024-03-14”
// for `urldate`. To change just the calendar format or just one part of a
// range, see @sec:date-helpers.
// ]

== Names
<sec:names>

Names (for `author`, `editor`, `translator`, etc.) are parsed by Citegeist and represented as dictionaries in #pergamon (cf. @fig:reference-dict). See Section 3.4 of the #link("https://mirrors.ctan.org/macros/latex/contrib/biblatex/doc/biblatex.pdf")[#biblatex manual] for details on how to specify names in #bibtex.

A name dictionary always contains the keys `given`, `family`, `prefix` (e.g. "von"), and `suffix` (e.g. "Jr."); some of these may be the empty string. If defined in the Bibtex entry, the dictionary may also contain the keys `given-initials` and `prefix-initials`, which abbreviate the given names ("Jean Pierre Simon" to "JPS") and the prefix ("de la" to "d"), respectively.

You can control how names are typeset in the bibliography using the `name-format` parameter in `format-reference`. For instance, the name format "`{given} {prefix} {family}`" typesets Arnold van Gennep as "Arnold van Gennep"; with "`{prefix} {family}, {given}`", he will be printed as "van Gennep, Arnold". This means that `format-reference` ignores the #biblatex `useprefix` field in the bib entry -- if a prefix exists and it occurs in the `name-format`, it will be printed in the bibliography.

By contrast, _citation_ styles are sensitive to the `useprefix` field. In the _authoryear_ style, the citation will be to "(van Gennep, 1909)" if `useprefix` is true in the Bibtex entry, and to "(Gennep, 1909)" if it isn't. Similarly, in the _alphabetic_ citation style, `useprefix` controls whether the prefix abbreviation is included in the label string ("dSau" vs. "Sau" for de Saussure).
The alphabetic style also prefers to show the `prefix-initials` if they are defined, falling back to the first character of the prefix if they are not. Note that `useprefix` is a part of the #biblatex name specification in the bib entry, not a Pergamon option.


Bibliography sorting is controlled by the `sorting` argument of `print-bibliography`, using a compact string inspired by #biblatex sorting templates. The sorting key `n` sorts by name.
By default, `n` ignores prefixes, so `van Gennep` sorts under `Gennep`. Pass `use-prefix-in-sorting: true` to `print-bibliography` to sort him under `van Gennep` instead.




#manual.api[
= API Reference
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

]

= Differences from #biblatex

I call #pergamon "#biblatex _inspired_" because #biblatex is a huge and complex library, and #pergamon will probably never
achieve full feature parity. Nonetheless, #pergamon covers a large part of the
functionality and configurability of #biblatex, and the feature gap closes with each release.

To get a sense of where we stand with respect to supporting #biblatex features, you can have a look
at #link("https://github.com/alexanderkoller/pergamon/blob/main/examples/biblatex-stresstest.typ")[biblatex-stresstest.typ].
It renders the #link("https://github.com/plk/biblatex/blob/dev/bibtex/bib/biblatex/biblatex-examples.bib")[biblatex-examples.bib]
from the official #biblatex Github repository, augmented with examples for a few additional entry types.
You can compare:

- #link("https://github.com/alexanderkoller/pergamon/blob/main/examples/biblatex-stresstest.pdf")[biblatex-stresstest.pdf], the
  result of compiling biblatex-stresstest.typ with Typst (i.e. the bibliography as rendered by #pergamon);
- #link("https://github.com/alexanderkoller/pergamon/blob/main/examples/stresstest-compiled-with-biblatex.pdf")[stresstest-compiled-with-biblatex.pdf],
  the result of rendering the same bibliography with #biblatex (using #link("https://github.com/alexanderkoller/pergamon/blob/main/biblatex-playground/stresstest-compiled-with-biblatex.tex")[this LaTeX file]).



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
- A `book` or `misc`  needs an
  author, editor, or translator, even if you supply a `shorthand`.
- You can translate the month names by passing, for example,
  `bibstring: (march: "März")` to `format-reference`. The date
  `2024-03-14` then appears as “14 März 2024”. The default formatter
  still uses English for `before`, `after`, `ca.`, and `BCE`. For example,
  `2024~` still appears as “ca. 2024”.
- `set`, `related`, and `pageref` are not yet supported.

= Changelog

==== Changes in 0.9.0 (unreleased)
Version 0.9.0 is a huge update that introduces several breaking changes. Follow the
#link("https://github.com/alexanderkoller/pergamon/blob/main/docs/MIGRATION-0.9.0.md")[migration guide] to update your styles and documents.

- Changed public API for citation and reference styles. Citation styles now own label generators; reference styles only render references.
- Bibliography
  entries are now paragraphs and no longer grids. They are styled through paragraph show rules, not arguments to `print-bibliography`.
- Citation styles support shorthands, abbreviated names and title-based
  labels for anonymous works. See @sec:shorthands.
- Greatly improved name and date parsing through Citegeist 0.4.0. Name formats support
  prefixes, suffixes and initials. You can customize date ranges, uncertain
  and approximate dates, BCE years and original publication dates
  (thanks to ironupiwada for the suggestion).
- Changed the internal structure of the reference dictionary, which had become messy.
- Entries can inherit fields through `crossref` and `xdata`. Citing enough
  children includes the parent of a `crossref` or `xref` in the bibliography.
- You can choose how to handle duplicate bibliography keys and undefined
  citations (thanks to navdeeprana, augustebaum and Nasenbaer39).
- Other improvements and bug fixes address reports by mo-mit, cuzbog and maxnoe.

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
