# Migrating from Pergamon 0.8.0 to 0.9.0

Pergamon 0.9.0 keeps more of the information in your bibliography, including
the parts of a person’s name and both ends of a date range. The biggest
change for style authors is how Pergamon makes that information available
in the reference dictionary.

If you use a built-in style without customizing it, the two changes you’re
most likely to see are [how names appear](#choosing-and-formatting-names)
and [which entries appear in the bibliography](#shared-bibliography-data).

## Reading a reference

In 0.8.0, the same dictionary held the author’s name as it appeared in
your bibliography file and the list of names Pergamon extracted from it.
It also held values Pergamon computed, such as the text used to sort the
entry. It was easy to mistake one kind of information for another.

In 0.9.0, you can tell where a value came from by where you find it.

| Part of the reference | What you’ll find there |
| --- | --- |
| `reference.fields` | Original bibliography fields, such as the author text in your file |
| `reference.parsed` | Names and dates broken down into parts, such as each author’s given and family names |
| `reference.derived` | Values Pergamon computes, such as the name it uses to sort the entry |
| `reference.style` | Information your citation style uses to print a label, such as a reference number |

This affects filters, sorting functions, custom styles and `if-citation`
show rules. For example, a filter that looks up the list of authors now
reads `reference.parsed.author` where it used to read
`reference.fields.parsed-author`.

Use this table to replace the part after `reference.` in your code.

| 0.8.0 | 0.9.0 |
| --- | --- |
| `fields.parsed-author` | `parsed.author` |
| `fields.parsed-date` | `parsed.date` |
| `fields.labelname` | `derived.labelname.value` |
| `fields.labelnamesource` | `derived.labelname.source` |
| `fields.sortstr` | `derived.sorting.name_key` |
| `fields.sortstr-author` | `derived.sorting.by_name_field.author` |
| `fields.extradate` | `derived.extradate` |
| `label-repr` | `derived.label_key` |
| `label` | `style` |

### Entries without an author

Pergamon can now cite works by title when there’s no suitable name, as
often happens with anonymous works. A style that assumes every entry has
a name can therefore fail on entries Pergamon now accepts.

An entry without an author may have no
`author` key at all. Use `reference.parsed.at("author", default: none)`
to get `none` in that case. Likewise, if Pergamon couldn’t find a name for
the citation, check whether `"labelname" in reference.derived` before
reading its `value` or `source`.

### Publication years and date ranges

Pergamon now keeps both ends of a date range so a style can display, for
example, “1998–2001”. A single publication date uses the same structure,
with the date stored under `start`. The year you used to read as `date.year` is now
`date.start.year`. If you want the first known year even for a range with
no start date, you can fall back to the end of the range.

**Before (0.8.0)**

```typ
#let publication-year(reference) = {
  let date = reference.fields.parsed-date
  if date != none { date.at("year", default: none) }
}
```

**After (0.9.0)**

```typ
#let publication-year(reference) = {
  let date = reference.parsed.at("date", default: none)
  if date == none { return none }
  let start = date.at("start", default: none)
  if start != none { return start.year }
  let end = date.at("end", default: none)
  if end != none { end.year }
}
```

## Generating and reading citation labels

A numeric style can now print a shorthand like `[ABC]` alongside numbered
labels like `[1]`. A pair of values for the number and its format no longer
describes every label. Pergamon now gives each style a dictionary in
`reference.style` where it can name the pieces of information it needs.

### If you use the numeric style

A shorthand replaces a number. For example, if the first two entries
are labeled `[S]` and `[1]`, the next bibliography starts at `[2]` with
`resume-after: auto`. To decide which entries need a number, the numeric
style now looks at the whole bibliography at once.

If you use `#refsection(style: numeric-style())` and let the bundle
supply the generator, your code already does this. If you pass the
numeric generator yourself, change both the argument name and the field
you read from the style. You can still customize the numbers with `.with`.

**Before (0.8.0)**

```typ
#let style = format-citation-numeric()
#let print-list = print-bibliography.with(
  label-generator: style.label-generator.with(format-string: "J{:02}"),
)
```

**After (0.9.0)**

```typ
#let style = format-citation-numeric()
#let print-list = print-bibliography.with(
  global-label-generator: style.global-label-generator.with(format-string: "J{:02}"),
)
```

The same change applies if you extract the generator from `numeric-style()`.
If you call it directly, pass `(start-index, references)`. The result is
`(labels, next-index)`, with one label pair per entry in the order you
supplied. For example, starting at 5 with a shorthand and one numbered
entry gives you two pairs and a next index of 6.

If your code works with several styles, the alphabetic and author-year
styles still use `label-generator`. A bundle supplies exactly one of the
two functions. To forward either kind to `print-bibliography`, use
`style.at("label-generator", default: auto)` and
`style.at("global-label-generator", default: auto)` for the corresponding
arguments. An explicit function overrides the bundle’s choice.

If you mix fixed offsets and automatic numbering, `resume-after: auto`
now continues from the preceding bibliography’s numbering. For example,
after a list that starts with `resume-after: 5` and prints `[6]`, the next
list starts at `[7]`. Previously Pergamon counted the rows printed in the
section and ignored the offset.

### If you generate your own labels

A per-entry generator still receives the row index and the reference.
Every row counts, including a shorthand. This keeps the index in step
with the one your reference formatter receives.

Your `label-generator` still returns two values. The first
holds the information your style needs to print the label. It must now be
a dictionary, even if you only store one number. The second is still a
string that Pergamon uses to tell when two labels coincide.

For example, a style that numbers its entries needs two small changes.
Give the number a name when you generate the label, then use that name
when you print it.

**Before (0.8.0)**

```typ
#let my-label-generator(index, reference) = {
  let number = index + 1
  (number, str(number))
}

#let my-reference-label(index, reference) = [#reference.label]
```

**After (0.9.0)**

```typ
#let my-label-generator(index, reference) = {
  let number = index + 1
  ((number: number), str(number))
}

#let my-reference-label(index, reference) = [#reference.style.number]
```

If you use a built-in generator with your own formatter, the fields you
need depend on the style.

| Style | Where to find the label |
| --- | --- |
| Alphabetic | Read `reference.style.label`. |
| Author-year | Read `left_label`, `label_date` and `extradate` from `reference.style`. |
| Numeric | Check `reference.style.kind`. For `"number"`, use `index` and `format-string`. For `"shorthand"`, print `value` instead. |

## Choosing and formatting names

Pergamon now keeps the parts of a name separate, so a style can include
“van” in “van Gennep” or put “Jr.” after the family name. The default
bibliography format now includes both prefixes and suffixes.
To keep the old appearance, set `name-format: "{given} {family}"` in your
reference style. For example, if you use the numeric style, you can write

```typ
#let style = numeric-style(
  reference: (name-format: "{given} {family}"),
)
```

### Choosing whose name appears in a citation

Pergamon now recognizes standard name fields such as `author`, `editor`
and `translator` automatically. Choosing which of those names to use in a
citation is a separate decision.

If you passed `name-fields` to `print-bibliography`, remove it. What you
do next depends on why you used it.

- If you wanted to control whose name appears in a citation, use
  `labelname-fields`. For example, `labelname-fields: ("author", "editor")`
  tells Pergamon to try the author first and then the editor.
- If you used a custom field, check whether Pergamon has already split it
  into names in `reference.parsed`. If it hasn’t, you’ll need to read the
  original text from `reference.fields` and interpret it in your style.

### Calling `format-name` directly

Pergamon now prepares a name format once and reuses it for every name in
the bibliography. That’s why `format-name` takes a prepared format and
the kind of name you’re printing, such as `"author"` or `"editor"`.

If you already pass a format string, the quickest fix is to rename
`format-name` to `format-name-formatstr`. If you relied on the old default,
pass `format: "{family}, {given}"` explicitly to preserve it. If you import
individual functions from Pergamon, remember to update the import too.

Here’s how to use the new function. Both examples print “Doe, Jane” for
an author named Jane Doe.

**Before (0.8.0)**

```typ
#let display-author(name) = format-name(name, format: "{family}, {given}")
```

**After (0.9.0)**

```typ
#let fmt = parse-name-format("{family}, {given}")
#let display-author(name) = format-name(name, "author", fmt)
```

If you’re writing a function that receives the reference style’s `options`,
you can pass `options.name-format` directly in place of `fmt`. Pergamon has
already prepared it for you.

If you use `family-names` to find or highlight a particular author, check
the spelling you compare against. When `use-prefix` is true, the result
can now be “van Gennep” where it used to be “Gennep”.

## Customizing fields, dates and titles

Pergamon now looks up a field by the name you know from your bibliography
file, such as `author` or `date`. It also lets a style format a complete
title or date in one place. For example, one pair of quotation marks can
enclose both the title and its subtitle.

If your custom field formatting has stopped taking effect, check the
field names first. In `pergamon-dev.printfield` calls and `format-fields`
overrides, drop the `parsed-` prefix. For instance, use `"author"` in
place of `"parsed-author"`.

### Dates

The same date formatter can now supply the year in a citation and the
date in the bibliography. If you supplied a `"parsed-date"` formatter, move your date
formatting code into a function with the signature
`format-date: (date, reference, field-name, options) => ...`. If you use
it for author-year citations, return a string such as `"2024"` or `none`.
Pergamon also uses that text to distinguish citations, so returning
Typst content such as `[2024]` will cause an error.

### Titles

Pergamon now combines the title and subtitle and applies any link before
it calls `format-title`. If you used `format-fields.title` to add quotation
marks or italics, move that formatting to `format-title`. Here’s how
to update a style that italicizes every title.

**Before (0.8.0)**

```typ
#let style = numeric-style(
  reference: (
    format-fields: (
      title: (value, reference, field, options, style) => emph(value),
    ),
  ),
)
```

**After (0.9.0)**

```typ
#let style = numeric-style(
  reference: (
    format-title: (reference, title, options) => emph(title),
  ),
)
```

If you call `pergamon-dev.link-title` directly, you now need to supply
the text you want to link. Change `pergamon-dev.link-title(reference, options)`
to `pergamon-dev.link-title(reference, options, title)`.

## Writing a citation formatter

Typst may reach a citation before it has laid out the bibliography.
In 0.8.0 your formatter received a string in that situation, just as it
did for a misspelled citation key. You can now distinguish the two cases.

If your formatter assumes every item that isn’t a string is a pair, add
a check for a pending citation before you unpack the pair.

| What your formatter receives | What to do |
| --- | --- |
| A string | Handle it as a missing citation key. |
| A dictionary with `kind: "pending-citation"` | Show a temporary placeholder using `entry.key`. Typst will try again on a later layout pass. |
| A `(label, metadata)` pair | Format the citation as before. |

## Shared bibliography data

An `@xdata` entry lets several works share information such as a publisher
and place of publication. Pergamon now leaves these shared details out of
the list of works, even when you use `show-all: true`.

If a work you expected to see has disappeared, check its entry type.
If you used `@xdata` for a work you want to cite in its own right, give
it an appropriate entry type, such as `@book`.
