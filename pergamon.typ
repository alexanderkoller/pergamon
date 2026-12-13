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
#let version = toml("typst.toml").package.version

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

#let llm-content(x) = [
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
  v#version, #date\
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


// construct code example, with the right Pergamon version interpolated in
#let example-raw = "#import \"@preview/pergamon:VERSION\": *

#add-bib-resource(read(\"bibliography.bib\"))

#refsection(style: numeric-style())[
  ... some text here ...
  #cite(\"bender20:_climb_nlu\")

  #print-bibliography()
]".replace("VERSION", version)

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

There are two fundamental ways in which a style can be specified in #pergamon.
The first is through a style bundle, as shown in the example in @sec:example:
You pass a style bundle to the refsection's `style` argument; the citations
within this refsection then use this bundle's citation style, and all calls
to `print-bibliography` in the refsection use the bundle's reference style.
This should be sufficient for most uses of #pergamon.

Alternatively, you can specify the citation and reference styles
separately:

// construct code example, with the right Pergamon version interpolated in
#let example-raw = "#import \"@preview/pergamon:VERSION\": *

#let style = format-citation-numeric()
#add-bib-resource(read(\"bibliography.bib\"))

#refsection(format-citation: style.format-citation)[
  ... some text here ...
  #cite(\"bender20:_climb_nlu\")

  #print-bibliography(
    format-reference:
      format-reference(reference-label: style.reference-label),
    global-label-generator: style.global-label-generator
  )
]".replace("VERSION", version)

#zebraw(lang: false, raw(example-raw, lang: "typ", block: true))

This will generate the same output as the original example
(as in @fig:example-output); the code is more complicated, but
makes the different components of the style bundle visible.
Notice that the refsection is only passed a citation style.
The `print-bibliography` function is passed a reference style
in the `format-reference` argument. #llm-content[The numeric style’s
`global-label-generator` assigns the labels used in both citations and
the bibliography.]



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
    #let style = format-citation-numeric()

    #refsection(format-citation: style.format-citation)[
      ... some text here ... #cite("bender20:_climb_nlu")
      #v(-1em)

      #print-bibliography(
       format-reference: format-reference(
          reference-label: style.reference-label,
          print-date-after-authors: true,
          format-quotes: it => it
       ),
       outlined: false,
       global-label-generator: style.global-label-generator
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
    reference-label: style.reference-label,
    print-date-after-authors: true,
    format-quotes: it => it
  ),
  global-label-generator: style.global-label-generator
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

The difference between the three builtin citation styles is illustrated in @fig:example-output (numeric), @fig:example-alphabetic (alphabetic), and @fig:example-authoryear (authoryear). _Numeric_ and _alphabetic_ both create a label for each bibliography entry;
in the case of _numeric_, the label is the position in the bibliography, and in the case of _alphabetic_, it is a unique string consisting of the first characters of the author names and the year. In both cases, these labels are displayed next to the references and also used as the string to which `#cite(key)` expands. By contrast, _authoryear_ does not display any labels next to the references; it expands `#cite(key)` to a string consisting of the last names of the authors and the year.

Some of the citation styles have options that will let you control the appearance of the citations in detail.
These are documented in @sec:package:builtin-citation. For instance, to enclose the year in the _authoryear_ style
in square brackets rather than round ones, you can replace line 4 in the above example with

#zebraw(lang: false,
```typ
#let style = format-citation-authoryear(format-parens: nn(it => [[#it]]))
```
)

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
    #let style = format-citation-authoryear()

    #refsection(format-citation: style.format-citation)[
      ... some text here ... #cite("bender20:_climb_nlu")
      #v(-1em)

      #print-bibliography(
       format-reference: format-reference(
          reference-label: style.reference-label,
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
       label-generator: style.label-generator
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
    reference-label: style.reference-label,
    print-date-after-authors: true,
    format-functions: (
      "maybe-with-date": (reference, options) => {
        name => {
          periods(
            name,
            (dev.date-with-extradate)(reference, options)
      )}},
  )),
  label-generator: style.label-generator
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
You can access the other formatting functions through the dictionary `pergamon-dev`, which you can access after importing #pergamon
(see the code above). The default date formatter hooks, such as `default-format-date`
and `default-format-date-range`, are also exported directly from #pergamon.


== Implementing your own styles from scratch
<sec:custom-styles>

If the customization options of the `format-functions` parameter are not enough for you,
you can also define your own #bibtypst style
-- either a reference style or a citation style or both. It is recommended to look at the
default styles in #link("https://github.com/alexanderkoller/pergamon/blob/main/src/citation-styles.typ")[citation-styles.typ]
and #link("https://github.com/alexanderkoller/pergamon/blob/main/src/reference-styles.typ")[reference-styles.typ]
 to get a clearer picture.

Implementing a reference style amounts to defining a Typst function that can be passed
as the `format-reference` argument to `print-bibliography`. Such a function receives
arguments `(index, reference)` containing the zero-based position of the
reference in the bibliography and a reference dictionary. A call to your function should
 return some `content`, which
will be displayed in the bibliography.

Reference dictionaries are a central data structure of #bibtypst. They represent the information
contained in a single bibliography entry and are explained in detail in @sec:reference.

Implementing a citation style is a little more involved, because a citation style consists of three different
functions:

#llm-content[
- The _label generator_ supplies one `(style-data, label-key)` pair for
  each reference. Pass `label-generator` to `print-bibliography` for a
  function that takes `(index, reference)` and returns one pair.
  For a style that needs the whole bibliography, pass `global-label-generator`
  instead. It takes `(start-index, references)` and returns `(labels, next-index)`,
  where `labels` contains one pair per reference in the same order and
  `next-index` continues numbering in the next bibliography.
  Both generators run before and after sorting with the same starting index.
  Only the second pass determines the continuation.

  `style-data` must be a dictionary. It is stored as
  `reference.style` and is private to the matching citation formatter and
  reference labeler. `label-key` must be a string. It is stored as
  `reference.derived.label_key` and shared code uses it for label sorting and
  collision detection. References with the same label key receive an
  `extradate`, such as the letter "a" in "Smith et al. (2025a)".
]

- The _reference labeler_ is passed as an argument to `format-reference`. It receives a reference
  dictionary and the bibliography position as arguments and returns content. If this content is not `none`,
  it will be typeset as the first column in the bibliography, next to the reference itself. Of the builtin
  citation styles, the reference labeler of `authoryear` always returns `none` (indicating a one-column
  bibliography layout), and the other two return their respective labels in square brackets. #bibtypst assumes
  that the reference labeler of a citation style either always returns `none` or never returns `none`,
  making for a consistent number of columns.

- The _citation formatter_ is passed as an argument to `refsection`. It is responsible for
  formatting the actual citations into content that is inserted into the document text.
  The citation formatter receives three arguments: an array of citation specifications, a citation
  form (cf. "Citation forms" in @sec:builtin-citation-styles), and an options
  dictionary (cf. "Citation options" in @sec:builtin-citation-styles). See the `format-citation` argument
  of the `refsection` function in @sec:package:main for details on the citation specifications.

#llm-content[
The dictionary produced by the label generator remains available as
`reference.style` when the reference labeler and citation formatter are called.
It is an opaque handoff between those separate style functions; other code
should not inspect its keys.
]




== Style bundles
<sec:style-bundles>

A style bundle is a dictionary that packages a reference style, a citation formatter,
and a label generator:

#zebraw(lang: false,
```typ
(
  citation-style: (citation formatter),
  reference-style: (reference style),
  label-generator: (label generator)
)
```)

#llm-content[
A bundle supplies exactly one generator. The numeric bundle uses
`global-label-generator` in place of `label-generator` above. Passing either
function explicitly to `print-bibliography` overrides the bundle’s choice.
]

The citation style also contains a reference labeler, which is used in the
construction of the reference style.

#pergamon comes with three builtin style bundles, each of which combines
the default reference style with one of the three builtin citation styles:

#align(center)[
#table(columns: 2,
    align: left + horizon,
    inset: (x: 1em, y: 0.7em),
    fill: (_, y) => if calc.odd(y) { rgb("EAF2F5") },

    [*citation style*], [*style bundle*],
    [`format-citation-numeric`], [`numeric-style`],
    [`format-citation-alphabetic`], [`alphabetic-style`],
    [`format-citation-authoryear`], [`authoryear-style`],
)
]

You can package your own citation and reference styles into a style bundle
using the `build-style` function, cf. @sec:package:style-bundles.

The functions `numeric-style` etc. also permit you to pass arguments to
the reference and citation styles they bundle, using their `reference`
and `reference` arguments. For instance, recall that we passed
arguments `print-date-after-authors` and `format-quotes` to the
reference style in @sec:builtin-reference. We can write this
example more succinctly by passing arguments through the
reference style:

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

Every refsection in a document has a unique identifier that distinguishes it from the other refsections.
These identifiers are prepended to the keys of the bibliography entries in every citation. You still write
`#cite("key")` in your document, with the same key that you also use in your #bibtex file; in a refsection with
identifier `id`, #bibtypst automatically converts this into a reference to `id-key`. The only situation where
you will notice that the keys were
modified is when a citation is undefined; in this case, Typst will warn you that the reference `id-key`
couldn't be resolved, rather than `key`.

You can specify the refsection identifier yourself by passing it as the `id` argument to the `refsection`
function. But typical usage will be to not specify an explicit `id` argument and let #bibtypst assign
a unique identifier automatically. In this case, the first refsection in the document will have the identifier
`none`, and the subsequent ones will be names `"ref1"`, `"ref2"`, and so on. When the identifier is `none`,
#bibtypst simply uses the `key` itself as the label, rather than prepending it with an identifier string.
For the frequent use case where the document has only one refsection, this will make error messages
easier to read.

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

A #bibtypst bibliography is displayed as a #link("https://typst.app/docs/reference/layout/grid/")[grid],
with one row per bibliography entry. The grid has one or two columns, depending on whether a first column
is needed to display a label or not.

You can style this grid by passing a dictionary in the `grid-style` argument of `print-bibliography`.
The values in this dictionary will be used to overwrite the default values.

In addition, the individual entries in the bibliography are typeset as paragraphs,
one per bib entry. You can style these paragraphs through `set par` rules, e.g.
to give the entries a hanging indentation.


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
    #let style = format-citation-authoryear()

    #refsection(format-citation: style.format-citation)[
      #hide[
      ... some text here ... #cite("bender20:_climb_nlu")
      ]
      #v(-2em)

      #print-bibliography(
      title: none,
       format-reference: format-reference(
          reference-label: style.reference-label,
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
       label-generator: style.label-generator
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

== Continuous numbering
<sec:continuous-numbering>

When you typeset a CV, it is sometimes useful to have separate bibliographies for
journal articles, papers in conference proceedings, and so on. In this case, you might want to
use the _numeric_ citation style to number all your references, and you might want to continue
counting the papers across the different bibliographies; if you have seven journal papers, you
want the first conference paper to be "[8]".

You can achieve this using the `resume-after` parameter of `print-bibliography`. If you pass the
number `7` for this parameter, the first entry in the bibliography will be labeled "[8]".

#llm-content[
Use `resume-after: auto` to continue from the preceding bibliography
in the same refsection. The first bibliography starts at 1 by default.
A shorthand occupies a row but uses no number. For example, after
`[S]` and `[1]`, the next numeric label is `[2]`. The row index passed to
the reference formatter still counts both entries.
]

Note that the use of `resume-after: auto` requires an additional iteration of the Typst layout algorithm
to converge. It might therefore slow down compilation a little and invite layout convergence issues.


== Highlighting references
<sec:highlighting>

The builtin `format-reference` function accepts a parameter `highlight`, which you
can use to highlight individual references in the bibliography. The
`highlight` function takes a `rendered-reference` as argument; this is a piece of content
representing the entire rendered bibliography entry, just before it is printed.
It also receives the corresponding reference dictionary and the position in the bibliography.

Let's say that you use the `keywords` field in your #bibtex entries to contain the keyword `highlight`
if you want to highlight the paper. You can then selectively highlight references like this:

#zebraw(lang: false,
```typ
#let f-r = format-reference(
  highlight: (rendered, reference, index) => {
   if "highlight" in reference.fields.at("keywords", default: ()) {
      [#text(size: 8pt)[#emoji.star.box] #rendered]
   } else {
      rendered
}})
```)

This will place a marker before each reference with the "highlight" keyword, and will leave
all other references unchanged.

#figure(
  manual.preview[
    #set align(left)
    #let style = format-citation-authoryear()

    #refsection(format-citation: style.format-citation)[
      #hide[
        ... some text here ... #cite("bender20:_climb_nlu")
      ]
      #v(-2em)

      #print-bibliography(
       title: none,
       format-reference: format-reference(
          reference-label: style.reference-label,
          highlight: (rendered, reference, index) => {
            if "highlight" in reference.fields.at("keywords", default: ()) {
              [#text(size: 8pt)[#emoji.star.box] #rendered]
            } else {
              rendered
            }
          }
       ),
       label-generator: style.label-generator
      )
    ]
  ],
  placement: top,
  caption: [Highlighting a reference.]
) <fig:highlighting>



== Customizing date formatting

#pergamon understands all date types that are exposed by the #link("https://github.com/typst/biblatex")[biblatex] crate, including date ranges, BCE dates, and approximate and uncertain dates.
Formatting of these dates is controlled by the `format-date` parameter of `format-reference`.
The same default implementation is used by the _authoryear_ citation style when it computes date labels, so nonstandard dates such as `2024~` or `-0031%` are rendered consistently in citations and references.
The helper functions `default-format-date-range`, `default-format-datetime`, `default-format-calendar-date`, `default-format-date-uncertain`, `default-format-date-approximate`, and `default-format-date-era` are exported as utilities for style authors, but are not separate `format-reference` parameters.

In addition, #pergamon parses all date fields that #biblatex supports: `date`, `eventdate`, `origdate`, and `urldate`. These are represented as part of the reference dictionary as described in @sec:dates. Just like #biblatex, #pergamon renders only `date` in its default reference and citation styles. You can modify this behavior through arguments to the reference and citation style bundle.
For example, the code below includes the `origdate` if it is defined and renders it as "origdate/date".


#zebraw(lang: false,
```typ
#let year(reference, field) = {
  str(reference.parsed.at(field).start.year)
}

#let orig-and-pub-date(date, reference, field-name, options) = {
  if field-name == "date" and "origdate" in reference.parsed {
    year(reference, "origdate") + "/" + year(reference, "date")
  } else {
    default-format-date(date, reference, field-name, options)
  }
}

#let style = authoryear-style(
  citation: (
    format-date: orig-and-pub-date,
  ),
  reference: (
    format-date: orig-and-pub-date,
  ),
)
```)

For example, for the #bibtex entry below, both references and citations will be rendered
as "Lynch and Frost (1991/2018)".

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



Note that this is not actually how the default `format-date` function is implemented.
The version in the example does not render date ranges, approximate dates, etc. correctly.
Furthermore, this implementation of `format-date` does not distinguish which `field-name`
we are rendering; it assumes it is `date` (and folds the contents of `origdate` into it).
Of course that's fine for this example, and may be fine for your #bibtex.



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
Thus, the labels in the second bibliography only stabil§ize in layout iteration 3, and the citations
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
The central data structure in #bibtypst is the _reference dictionary_, which
represents one bibliography entry. #link("https://typst.app/universe/package/citegeist/")[Citegeist]
creates the initial dictionary from a #bibtex file; #bibtypst then normalizes
parsed values and adds derived and style-specific information.

The top-level `entry_key` and `entry_type` identify the entry. The remaining
data is organized by ownership:

- `fields` contains the raw bibliography fields. This includes standard fields
  such as `author` and `title`, less common standard fields such as `keywords`,
  and arbitrary custom fields such as `award`.
- `parsed` contains Citegeist's parsed values under their logical field names.
  For example, `parsed.author` is an array of name-part dictionaries and
  `parsed.date` is a parsed date dictionary.
- `derived` contains reusable values computed by #bibtypst. `labelname` and
  `labeltitle` record both a selected `value` and its source field. `sorting`
  contains cached sorting values. `label_key` is the string used for generated
  label sorting and collision detection, and `extradate` is the zero-based
  collision number when one is needed.
- `style` is an opaque dictionary owned by the active citation style. Its keys
  are interpreted only by the matching citation formatter and reference
  labeler. The value of `style` is always a dictionary, but different styles
  may use different keys.

The raw bibliography fields `label` and `shorthand` stay under `fields`. They
are input data and are distinct from the generated, style-private dictionary at
the top-level `style` key.

Code that formats a logical field should normally use `printfield`. For parsed
names and dates, `printfield(reference, "author", options)` and
`printfield(reference, "date", options)` automatically use `parsed.author` and
`parsed.date`; there are no separate public `parsed-author` or `parsed-date`
field names.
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

The default `default-format-datetime` utility (in `dates.typ`) formats a parsed datetime,
including
the time of day when `show-date-times` is true. It delegates the date-only part
to `default-format-calendar-date`, which uses `field-name` to choose between two
built-in calendar-date styles. For `date`, `eventdate`, and `origdate`, it
uses a long human-readable style with localized month names: `2024-03-14` becomes
`14 March 2024`, `2024-03` becomes `March 2024`, and `2024` remains `2024`.
For `urldate`, it uses a short numeric style: the same values become
`2024-03-14`, `2024-03`, and `2024`.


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

#let x = tidy.parse-module(read("src/dates.typ"), scope: scope)
#manual.reference(x, show-outline: false)

#let x = tidy.parse-module(read("src/bibstrings.typ"), scope: scope)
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
- Anonymous entries can use title-based labels when the entry type permits
  missing names. For example, a `manual` needs only a title, while a `book`
  or `misc` still requires an author, editor, or translator.
- Month names follow the bibliography strings. The default date formatter
  uses English for `before`, `after`, `ca.`, and `BCE`.
]
- `set`, `related`, and `pageref` are not yet supported.


= Changelog

==== Changes in 0.9.0 (unreleased)
- Support for `crossref`, `xref`, and `xdata`: crossref picks up parent data, and crossref/xref parents are included in the bibliography if enough children are.
- More flexible handling of undefined and duplicated reference keys (thanks to navdeeprana, augustebaum, and Nasenbaer39 for suggestions).
- Multiple small improvements and bugfixes (thanks to mo-mit, cuzbog, and maxnoe for the issues).
#llm-content[
- Citegeist 0.4.0 supplies parsed names and dates. Name formats support
  prefixes, suffixes, and initials. Date formats support ranges, uncertainty,
  approximation, and BCE years. Use `format-date` to customize the output
  (thanks to ironupiwada for the suggestion).
- Anonymous entries can use `label` or a title in author-year and alphabetic
  citations. A `shorthand` replaces the citation label in all three styles
  and consumes no number in the numeric style.

*Upgrading custom styles from 0.8.0*

- Replace `reference.fields.parsed-author` with `reference.parsed.author`.
  See @sec:reference for the new locations of parsed dates, derived fields,
  and style data.
- Rename calls to the old `format-name` to `format-name-formatstr`, or
  prepare the format once with `parse-name-format` for the new `format-name`.
- When wiring the numeric style manually, pass
  `global-label-generator: style.global-label-generator` to `print-bibliography`.
  With `numeric-style()`, the bundle supplies this automatically.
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
