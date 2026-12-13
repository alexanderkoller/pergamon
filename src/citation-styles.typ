#import "@preview/oxifmt:1.0.0": strfmt

#import "bibstrings.typ": default-long-bibstring, default-short-bibstring
#import "bib-util.typ": fd, ifdef, type-aliases, nn, concatenate-names
#import "names.typ": is-andothers-name, labelalpha-name
#import "dates.typ": get-date, date-year, default-format-date
#import "templating.typ": fjoin

// #let pending-citation-placeholder(key) = [*?#key?*]

#let handle-missing-citation(entry, missing-citation, missing-citation-placeholder) = {
  if type(entry) == dictionary and entry.at("kind", default: none) == "pending-citation" {
    return [*?#entry.key?*] // pending-citation-placeholder(entry.key)
  }

  let key = entry
  if missing-citation == "error" {
    panic("Undefined citation key '" + key + "'.")
  } else if missing-citation == "placeholder" {
    missing-citation-placeholder(key)
  } else {
    panic("Unknown missing-citation policy '" + missing-citation + "'.")
  }
}

//////////////////////////////////////////////////////////////////////////
//
// Builtin citation styles:
// alphabetic, numeric, authoryear
//
////////////////////////////////////////////////////////////////////////////

#let label-parts-alphabetic(reference) = {
  let extradate = if "extradate" in reference.derived {
    numbering("a", reference.derived.extradate + 1)
  } else {
    ""
  }

  (reference.style.label, extradate)
}

/// The _alphabetic_ citation style renders citations in a form like "[BK20]". The citation string
/// consists of abbreviations derived from the authors' label names.
/// See @fig:example-alphabetic for an example.
///
/// If there are
/// too many authors, the symbol "+" is appended to the citation string to indicate
/// "et al.", e.g. "[YDZ+25]". What constitutes "too many" is controlled by the `maxalphanames` parameter.
///
/// If there is only one author, the first few characters of the author name are displayed instead,
/// as in "[Knu90]". The number of characters is controlled by the `labelalpha` parameter.
///
/// If more than one reference would receive the same citation string under this policy,
/// the style appends an "extradate" character. For example, if two papers would receive
/// the label "[BDF+20]", then the first one (in the sorting order of the bibliography)
/// will be replaced by "[BDF+20a]" and the second one by "[BDF+20b]".
///
/// Name prefixes
/// such as `van` or `de` contribute to the abbreviation when the `useprefix` field in
/// the bib entry is true. In this case, they are abbreviated preferentially by their
/// prefix initials, then by the first character of the prefix. Prefix characters do not
/// count towards the characters considered by `maxalphanames` and `minalphanames`.
///
/// The function `format-citation-alphabetic` returns a dictionary with keys
/// `format-citation`, `label-generator`, and `reference-label`. You can use the values
/// under these keys as arguments to `refsection`, `print-bibliography`, and `format-reference`,
/// respectively.
#let format-citation-alphabetic(
    /// The maximum number of authors that will be printed in a citation string.
    /// If the actual number of authors exceeds this value, the symbol specified under
    /// `labelalphaothers` below will be appended to indicate that the author
    /// list was truncated.
    ///
    /// -> int
    maxalphanames: 3,

    /// The number of author initials to keep when author lists are truncated
    /// because their length exceeded `maxalphanames`. With minalphanames = 2,
    /// you get "[AB+26]"; with minalphanames = 3, you get "[ABC+26]".
    ///
    /// Note that `maxalphanames` controls _whether_ long author lists get
    /// truncated, and `minalphanames` controls _how many_ authors get included
    /// in the truncated author list. Therefore, `minalphanames` can never be
    /// greater than `maxalphanames`. If you pass a larger value, it will instead
    /// be set to `maxalphanames`.
    ///
    /// If you pass `none` (the default), `minalphanames` defaults to `maxalphanames`.
    ///
    /// -> int | none
    minalphanames: none,

    /// The maximum number of characters that will be printed for single-authored papers.
    /// -> int
    labelalpha: 3,

    /// The "et al" character that is appended if the number of authors exceeds the
    /// value of the `maxalphanames` parameter.
    ///
    /// Note that this argument really has to be a string, not content,
    /// because it is used in the construction of the reference labels.
    ///
    /// -> str
    labelalphaothers: "+",

    /// The string that separates the author and year in the `p` citation form.
    ///
    /// -> str | content
    citation-separator: ", ",

    /// Wraps text in square brackets. The argument needs to be a function
    /// that takes one argument (`str` or `content`) and returns `content`.
    ///
    /// It is essential that if the argument is `none`, the function must
    /// also return `none`. This can be achieved conveniently with the `nn`
    /// function wrapper, see @sec:package:utility.
    ///
    /// -> function
    format-brackets: nn(it => [[#it]]),

    /// Controls how citations to undefined bibliography keys are handled.
    /// The value `"error"` aborts with an error; the value `"placeholder"`
    /// renders `missing-citation-placeholder`.
    ///
    /// -> str
    missing-citation: "placeholder",

    /// Renders a placeholder for an undefined citation key when
    /// `missing-citation` is `"placeholder"`.
    ///
    /// -> function
    missing-citation-placeholder: key => [*?#key?*],
  ) = {

    // correct minalphanames
    minalphanames = if minalphanames == none {
      maxalphanames
    } else if minalphanames > maxalphanames {
      maxalphanames
    } else {
      minalphanames
    }

  let formatter(reference-dict, form) = {
    let (reference-label, extradate) = label-parts-alphabetic(reference-dict.reference)

    if form == "n" {
      [#reference-label#extradate]
    } else {
      return [[#reference-label#extradate]]
    }
  }


  let list-formatter(reference-dicts, form, options) = {
    let individual-form = "n"
    let individual-citations = reference-dicts.map(x => {
      if type(x) == str {
        handle-missing-citation(x, missing-citation, missing-citation-placeholder)
      } else if type(x) == dictionary and x.at("kind", default: none) == "pending-citation" {
        handle-missing-citation(x, missing-citation, missing-citation-placeholder)
      } else {
        let lbl = x.at(0)
        let reference = x.at(1)
        link(label(lbl), formatter(reference, individual-form))
      }
    })

    let joined = individual-citations.join(citation-separator)
    if form != "n" {
      format-brackets(joined)
    } else {
      joined
    }
  }

  let label-generator(index, reference) = {
    let title-abbreviation(title) = {
      let trimmed = title.trim()
      let words = trimmed.split(regex("[^A-Za-z0-9]+")).filter(word => word != "")
      let base = if words.len() > 0 { words.first() } else { trimmed }
      base.codepoints().slice(0, labelalpha).join()
    }

    let shorthand = fd(reference, "shorthand", (:))
    let label = fd(reference, "label", (:))
    let labelname-data = reference.derived.at("labelname", default: none)
    let labelnames = if labelname-data != none { labelname-data.value } else { none }
    let labeltitle-data = reference.derived.at("labeltitle", default: none)
    let labeltitle = if labeltitle-data != none { labeltitle-data.value } else { none }

    // check for "and others", so we can enforce "+"
    let andothers = labelnames != none and labelnames.len() > 0 and is-andothers-name(labelnames.last())
    if andothers {
      labelnames = labelnames.slice(0, labelnames.len() - 1)
    }

    let abbreviation = if shorthand != none {
      shorthand
    } else if label != none {
      label
    } else if labelnames != none and labelnames.len() == 0 and andothers {
      labelalphaothers
    } else if labelnames != none and labelnames.len() == 1 {
      labelalpha-name(labelnames.at(0), family-width: labelalpha) + if andothers { labelalphaothers } else { "" }
    } else if labelnames != none {
      let labelalpha-names = labelnames.map(name => labelalpha-name(name, family-width: 1))
      if labelalpha-names.len() > maxalphanames {
        labelalpha-names.slice(0, minalphanames).join("") + labelalphaothers
      } else {
        labelalpha-names.join("") + if andothers { labelalphaothers } else { "" }
      }
    } else if labeltitle != none {
      title-abbreviation(labeltitle)
    } else {
      title-abbreviation(reference.entry_key)
    }

    let date = get-date(reference, "date")
    let year = if shorthand != none {
      ""
    } else if date != none and date-year(date) != none {
      str(date-year(date)).slice(-2)
    } else {
      ""
    }

    let lbl = strfmt("{}{}", abbreviation, year) // calc.rem(paper-year(reference), 100))
    ((label: lbl), lbl)
  }

  let reference-label(index, reference) = {
    let (reference-label, extradate) = label-parts-alphabetic(reference)
    [[#reference-label#extradate]]
  }

  ("format-citation": list-formatter, "label-generator": label-generator, "reference-label": reference-label)
}



/// The _authoryear_ citation style renders citations in a form like "(Bender and Koller 2020)".
/// The citation string consists of a sequence of the authors' family names.
/// See @fig:example-authoryear
/// for an example.
///
/// If a paper has more than two authors, only the first author will be printed,
/// together with the symbol "et al.".
///
/// If more than one reference would receive the same citation string under this policy,
/// the style appends an "extradate" character. For example, if two papers would receive
/// the label "(Yao et al. 2025)", then the first one (in the sorting order of the bibliography)
/// will be replaced by "(Yao et al. 2025a)" and the second one by "(Yao et al. 2025b)".
///
/// Name prefixes
/// such as `van` or `de` contribute to the abbreviation when the `useprefix` field in
/// the bib entry is true "(van Gennep, 1909)" vs. "(Gennep, 1909)".
///
/// The _authoryear_ citation style supports a particularly rich selection of citation forms
/// (see @fig:citation-forms).
///
/// The function `format-citation-authoryear` returns a dictionary with keys
/// `format-citation`, `label-generator`, and `reference-label`. You can use the values
/// under these keys as arguments to `refsection`, `print-bibliography`, and `format-reference`,
/// respectively.
#let format-citation-authoryear(
  /// Wraps text in round brackets. The argument needs to be a function
  /// that takes one argument (`str` or `content`) and returns `content`.
  ///
  /// It is essential that if the argument is `none`, the function must
  /// also return `none`. This can be achieved conveniently with the `nn`
  /// function wrapper, see @sec:package:utility.
  ///
  /// -> function
  format-parens: nn(it => [(#it)]),

  /// Wraps text in square brackets. The argument needs to be a function
  /// that takes one argument (`str` or `content`) and returns `content`.
  ///
  /// It is essential that if the argument is `none`, the function must
  /// also return `none`. This can be achieved conveniently with the `nn`
  /// function wrapper, see @sec:package:utility.
  ///
  /// -> function
  format-brackets: nn(it => [[#it]]),

  /// The string that separates the author and year in the `p` citation form.
  ///
  /// -> str | content
  author-year-separator: " ",

  /// Separator symbol to connect the citations for the different keys.
  /// -> str | content
  citation-separator: "; ",

  /// Whether to merge consecutive citations that share the same author(s)
  /// into a single group. When enabled, `#cite("doe2023", "doe2024")`
  /// renders as "(Doe 2023, 2024)" instead of "(Doe 2023; Doe 2024)".
  /// -> bool
  merge-citations: true,

  /// Separator symbol to connect years within a merged citation group.
  /// When multiple consecutive citations share the same author(s),
  /// they are merged into a single group (e.g. "Author (2023, 2024)").
  /// This separator is placed between the years within such a group.
  /// Only used when `merge-citations` is `true`.
  /// -> str | content
  merge-separator: ", ",

  /// Formats the date component of authoryear citation labels from a parsed
  /// date representation.
  ///
  /// The function receives `(date, reference, field-name,
  /// options)` and should return a string or `none`. The returned string is used
  /// both for the displayed citation date and for extradate collision detection.
  /// If the reference has no parsed publication date, or if the function returns
  /// `none`, the citation label uses `options.bibstring.nodate`.
  ///
  /// The `format-date` function used here should be consistent with the
  /// `format-date` function that was passed to `format-reference`.
  /// By default, the function `default-format-date` is used in both places.
  ///
  /// -> function
  format-date: default-format-date,

  /// The string that separates the prefix from the citation.
  /// -> str
  prefix-separator: " ",

  /// The string that separates the suffix from the citation.
  /// -> str
  suffix-separator: ", ",

  /// When typesetting lists (e.g. author names), #bibtypst will use this
  /// delimiter to combine list items before the last one.
  ///
  /// Will typically match the `list-middle-delim` argument of
  /// @format-reference.
  ///
  /// -> str | content
  list-middle-delim: ", ",

  /// When typesetting lists (e.g. author names), #bibtypst will use this
  /// delimiter to combine the items of lists of length two.
  ///
  /// Will typically match the `list-end-delim-two` argument of
  /// @format-reference.
  ///
  /// -> str | content
  list-end-delim-two: " and ",

  /// When typesetting lists (e.g. author names), #bibtypst will use this
  /// delimiter in lists of length three of more to combine the final
  /// item in the list with the rest.
  ///
  /// Will typically match the `list-end-delim-many` argument of
  /// @format-reference.
  ///
  /// -> str | content
  list-end-delim-many: ", and ",

  /// Overrides entries in the bibstring table. The bibstring table is a dictionary
  /// that maps language-independent
  /// IDs of bibliographic constants (e.g. "in") to
  /// their language-dependent surface forms (such as "In: " or "edited by").
  /// The ID-form pairs you specify in the `bibstring` argument will overwrite
  /// the default entries.
  ///
  /// Will typically match the `bibstring` argument of
  /// @format-reference.
  ///
  /// See the documentation for @default-long-bibstring in @sec:package:utility for
  /// more information on the bibstring table.
  ///
  /// -> dictionary
  bibstring: (:),

  /// Selects whether the long or short versions of the bibstrings should be used
  /// by default. This controls the rendering of "et al." and "n.d.".
  /// Acceptable values are "long" and "short". See the documentation
  /// of @default-long-bibstring for details.
  ///
  /// -> str
  bibstring-style: "short",

  /// Maximum number of names that are displayed in name lists (author, editor, etc.).
  /// If the actual number of names exceeds `maxnames`, only the first `maxnames`
  /// names are shown and `bibstring.andothers` ("et al.") is appended.
  ///
  /// This parameter is modeled after the `maxnames`/`maxcitenames` option
  /// in #biblatex. Just like `maxbibnames` is not necessarily the same as
  /// `maxcitenames`, the value of `maxnames` here need not match the value
  /// of `maxnames` in @format-reference.
  ///
  /// -> int
  maxnames: 2,

  /// Minimum number of names that are displayed in name lists (author, editor, etc.).
  /// This can be used in conjunction with `maxnames` to create name lists like
  /// "Jones, Smith et al." (minnames = 2, maxnames = 2).
  ///
  /// `minnames` trumps `maxnames`: That is, if the name list is at least as long
  /// as `minnames`, the reference will show `minnames` names, even if this exceeds
  /// `maxnames`. In typical use cases, `minnames` will be less or equal than `maxnames`,
  /// so this situation will usually not occur.
  ///
  /// This parameter is modeled after the `minnames`/`mincitenames` option
  /// in #biblatex. Just like `minbibnames` is not necessarily the same as
  /// `mincitenames`, the value of `minnames` here need not match the value
  /// of `names` in @format-reference.
  ///
  /// -> int
  minnames: 1,

  /// Controls how citations to undefined bibliography keys are handled.
  /// The value `"error"` aborts with an error; the value `"placeholder"`
  /// renders `missing-citation-placeholder`.
  ///
  /// -> str
  missing-citation: "placeholder",

  /// Renders a placeholder for an undefined citation key when
  /// `missing-citation` is `"placeholder"`.
  ///
  /// -> function
  missing-citation-placeholder: key => [*?#key?*],

) = {
  let default-bibstring = if bibstring-style == "short" { default-short-bibstring } else {default-long-bibstring }
  let options = (
    list-middle-delim: list-middle-delim,
    list-end-delim-two: list-end-delim-two,
    list-end-delim-many: list-end-delim-many,
    bibstring: default-bibstring + bibstring,
    minnames: minnames,
    maxnames: maxnames,
    format-date: format-date,
    suppressed-fields: (:),
    show-date-times: false,
    show-date-seconds: false,
    show-date-timezones: false,
  )

  let label-name(name) = {
    let prefix = name.at("prefix", default: "")
    let family = name.at("family", default: "")

    if name.at("use-prefix", default: false) and prefix != "" {
      prefix + " " + family
    } else {
      family
    }
  }

  let formatted-labelname(reference) = {
    let labelname-data = reference.derived.at("labelname", default: none)
    if labelname-data == none {
      none
    } else {
      let labelname = labelname-data.value
      let andothers = labelname.len() > 0 and is-andothers-name(labelname.last())
      if andothers {
        labelname = labelname.slice(0, labelname.len() - 1)
      }
      let names = labelname.map(label-name)
      concatenate-names(names, options: options, minnames: options.minnames, maxnames: options.maxnames, andothers: andothers)
    }
  }

  let authoryear-left-label(reference) = {
    let name = formatted-labelname(reference)
    if name != none {
      name
    } else {
      let fallback = fd(reference, "label", (:))
      if fallback != none {
        fallback
      } else {
        let title = reference.derived.at("labeltitle", default: none)
        if title != none { title.value } else { reference.entry_key }
      }
    }
  }

  let authoryear-collision-context(reference) = {
    let name = formatted-labelname(reference)
    if name != none {
      name
    } else {
      let fallback = fd(reference, "label", (:))
      if fallback != none {
        fallback
      } else {
        let title = reference.derived.at("labeltitle", default: none)
        if title != none { title.value } else { reference.entry_key }
      }
    }
  }

  let formatter(reference-dict, form) = {
    let shorthand = fd(reference-dict.reference, "shorthand", (:))
    if shorthand != none {
      return shorthand
    }

    // Access the private data computed by the matching label generator.
    let style-data = reference-dict.reference.style
    let authors-str = style-data.left_label
    let label-date = style-data.label_date
    let extradate = style-data.extradate
    let label-date-defined = label-date != options.bibstring.nodate
    let extradate = if extradate == none {
      // no extradate, so use empty string
      ""
    } else if label-date-defined {
      // label date is defined - no need to wrap extradate in brackets
      extradate
    } else if form in ("t", "g", "p", auto) {
      // extradate is inside parentheses
      format-brackets(extradate)
    } else {
      format-parens(extradate)
    }

    if form == "name" {
      authors-str
    } else if form == "year" {
      [#label-date#extradate]
    } else if form == "t" {
      // can't concatenate with strfmt because format-parens(label-date) is not a string
      [#authors-str #format-parens([#label-date#extradate])]
    } else if form == "g" {
      [#{authors-str}'s #format-parens([#label-date#extradate])]
    } else if form == "n" {
      [#authors-str#author-year-separator#label-date#extradate]
    } else { // auto or "p"
      format-parens([#authors-str#author-year-separator#label-date#extradate])
    }
  }

  // Formats the label-date+extradate part of a single citation entry.
  // Returns linked content like "2024a".
  let format-date-part(lbl, reference, form) = {
    let shorthand = fd(reference.reference, "shorthand", (:))
    if shorthand != none {
      return link(label(lbl), shorthand)
    }

    let style-data = reference.reference.style
    let authors-str = style-data.left_label
    let label-date = style-data.label_date
    let extradate = style-data.extradate
    let label-date-defined = label-date != options.bibstring.nodate
    let extradate = if extradate == none {
      ""
    } else if label-date-defined {
      extradate
    } else if form in ("t", "g", "p", auto) {
      format-brackets(extradate)
    } else {
      format-parens(extradate)
    }
    link(label(lbl), [#label-date#extradate])
  }

  // Formats a merged group of citations that share the same author string.
  // The years are joined with merge-separator; the author appears once.
  let format-merged-group(authors-str, entries, form) = {
    let date-parts = entries.map(e => format-date-part(e.label, e.entry, form))
    let dates-joined = date-parts.join(merge-separator)

    if form == "t" {
      [#authors-str #format-parens(dates-joined)]
    } else if form == "g" {
      [#{authors-str}'s #format-parens(dates-joined)]
    } else { // "n" (used for "p"/auto individual-form too)
      [#authors-str#author-year-separator#dates-joined]
    }
  }

  let list-formatter(reference-dicts, form, options) = {
    let prefix = options.at("prefix", default: none)
    let suffix = options.at("suffix", default: none)

    let individual-form = if form == "p" or form == auto { "n" } else { form }

    // Group consecutive citations by author string for merging.
    let groups = ()
    for entry in reference-dicts {
      if type(entry) == str {
        // Undefined citation — cannot merge
        groups.push((author: none, authors-str: none, entries: ((label: none, entry: entry),)))
      } else if type(entry) == dictionary and entry.at("kind", default: none) == "pending-citation" {
        groups.push((author: none, authors-str: none, entries: ((label: none, entry: entry),)))
      } else {
        let lbl = entry.at(0)
        let reference = entry.at(1)
        let authors-str = reference.reference.style.left_label
        let author-key = repr(authors-str)

        if merge-citations and groups.len() > 0 and groups.last().author == author-key {
          groups.last().entries.push((label: lbl, entry: reference))
        } else {
          groups.push((
            author: author-key,
            authors-str: authors-str,
            entries: ((label: lbl, entry: reference),)
          ))
        }
      }
    }

    // Format each group
    let formatted-groups = groups.map(group => {
      if group.author == none {
        // undefined citation
        let e = group.entries.first()
        handle-missing-citation(e.entry, missing-citation, missing-citation-placeholder)
      } else if group.entries.len() == 1 {
        // single citation — use existing formatter
        let e = group.entries.first()
        link(label(e.label), formatter(e.entry, individual-form))
      } else {
        // merged group — author once, multiple years
        format-merged-group(group.authors-str, group.entries, individual-form)
      }
    })

    let joined = formatted-groups.join(citation-separator)
    let joined-with-affixes = fjoin(suffix-separator,
      fjoin(prefix-separator, prefix, joined),
      suffix
    )

    if form == "p" or form == auto {
      format-parens(joined-with-affixes)
    } else {
      joined-with-affixes
    }
  }


  let label-generator(index, reference) = {
    let shorthand = fd(reference, "shorthand", (:))
    let date = get-date(reference, "date")
    let label-date = (options.format-date)(date, reference, "date", options)
    if label-date == none {
      label-date = options.bibstring.nodate
    }

    if type(label-date) != str {
      panic("format-date in format-citation-authoryear must return a string or none.")
    }

    let extradate = if "extradate" in reference.derived {
      numbering("a", reference.derived.extradate + 1)
    } else {
      none
    }

    let authors-str = if shorthand != none { shorthand } else { authoryear-left-label(reference) }

    let style-data = (
      left_label: authors-str,
      label_date: label-date,
      extradate: extradate,
    )
    let collision-context = if shorthand != none { shorthand } else { authoryear-collision-context(reference) }
    let collision-extradate = if extradate == none { "" } else { extradate }
    let lbl-repr = strfmt("{} {}{}", collision-context, label-date, collision-extradate)

    (style-data, lbl-repr)
  }

  ("format-citation": list-formatter, "label-generator": label-generator, "reference-label": (index, reference) => none)
}

/// The _numeric_ citation style renders citations in a form like "[1]".
/// Entries with a shorthand display it without consuming a number.
/// See @fig:example-output
/// for an example.
///
/// The function `format-citation-numeric` returns a dictionary with keys
/// `format-citation`, `global-label-generator`, and `reference-label`. You can use the values
/// under these keys as arguments to `refsection`, `print-bibliography`, and `format-reference`,
/// respectively.
///
/// Note that the `global-label-generator` of this citation style takes an optional argument
/// `format-string` that controls how the numeric index (1, 2, 3, ...) is translated into
/// the actual label. You can pass an oxifmt format string; by default it is `"{}"`, such that
/// the index is rendered without any changes. If you want e.g. labels J01, J02, ...,
/// you can pass `global-label-generator.with(format-string: "J{:02}")` to `print-bibliography`
/// instead. Note that the numeric citation style still assumes that the labels of all
/// references are different; there is no support for extradates like in the authoryear style.
/// Thus you should probably make sure that `{}` occurs in the format string somewhere.
#let format-citation-numeric(
    /// Determines whether sequences of three or more subsequent citation indices
    /// should be compacted into a range. If `true`, a citation [1, 2, 3, 5, 6]
    /// is instead rendered as [1--3, 5, 6].
    ///
    /// Note that the citation style does not do anything particular to sort
    /// the citation indices within the same citation. The citation [3, 2, 1]
    /// will still be rendered as [3, 2, 1] and not as [1--3].
    ///
    /// -> bool
    compact: false,

    /// The string that separates the different citations when `cite`
    /// is called with multiple references (e.g. [1, 3, 15]).
    ///
    /// -> str | content
    citation-separator: ", ",

    /// The string that separates the two ends of a range, if
    /// the `compact` parameter is set to `true`.
    ///
    /// -> str | content
    compact-separator: [--],

    /// Wraps text in square brackets. The argument needs to be a function
    /// that takes one argument (`str` or `content`) and returns `content`.
    ///
    /// It is essential that if the argument is `none`, the function must
    /// also return `none`. This can be achieved conveniently with the `nn`
    /// function wrapper, see @sec:package:utility.
    ///
    /// -> function
    format-brackets: nn(it => [[#it]]),

    /// Controls how citations to undefined bibliography keys are handled.
    /// The value `"error"` aborts with an error; the value `"placeholder"`
    /// renders `missing-citation-placeholder`.
    ///
    /// -> str
    missing-citation: "placeholder",

    /// Renders a placeholder for an undefined citation key when
    /// `missing-citation` is `"placeholder"`.
    ///
    /// -> function
    missing-citation-placeholder: key => [*?#key?*],
  ) = {
  let list-formatter(reference-dicts, form, options) = {
    let individual-citations = reference-dicts.map(x => {
      if type(x) == str {
        handle-missing-citation(x, missing-citation, missing-citation-placeholder)
      } else if type(x) == dictionary and x.at("kind", default: none) == "pending-citation" {
        handle-missing-citation(x, missing-citation, missing-citation-placeholder)
      } else {
        let lbl = x.at(0) // str: label to link to (refid-key)
        let reference = x.at(1) // dict: augmented reference dictionary

        let label-data = reference.reference.style
        if label-data.kind == "shorthand" {
          link(label(lbl), label-data.value)
        } else {
          let index = label-data.index
          let format-string = label-data.format-string
          let formatted = strfmt(format-string, index)
          (index, link(label(lbl), formatted))
        }
      }
    })

    let joined = if compact {
      // If "compact" is requested, we suppress subsequent numbers in runs
      // of at least three: 1, 2, 3, 5, 6 becomes [1-3, 5, 6].
      // This requires a bit of indexing gymnastics.
      let pieces = ()
      let last-emitted-ix = none

      for (i, cit) in individual-citations.enumerate() {
        if type(cit) == array {
          let this-ix = cit.at(0)

          // index of previous citation in group, if exists
          let prev-ix = if i > 0 and type(individual-citations.at(i - 1)) == array {
            individual-citations.at(i - 1).at(0)
          } else {
            -100
          }

          // index of next citation in group, if exists
          let next-ix = if i < individual-citations.len() - 1 and type(individual-citations.at(i + 1)) == array {
            individual-citations.at(i+1).at(0)
          } else {
            -100
          }

          if i == 0 {
            // first element in citation doesn't get a separator
            pieces.push(cit.at(1))
            last-emitted-ix = this-ix
          } else if prev-ix == this-ix - 1 {
            // continue range
            if next-ix == this-ix + 1 {
              // ignore this citation, it is inside a compact range
            } else {
              // last citation of compact range
              if last-emitted-ix == this-ix - 1 {
                pieces.push(citation-separator)
              } else {
                pieces.push(compact-separator)
              }
              pieces.push(cit.at(1))
              last-emitted-ix = this-ix
            }
          } else {
            // start new range
            pieces.push(citation-separator)
            pieces.push(cit.at(1))
            last-emitted-ix = this-ix
          }
        } else {
          // undefined citation - not an array
          if i > 0 {
            pieces.push(citation-separator)
          }
          pieces.push(cit)
          last-emitted-ix = none
        }
      }

      pieces.join("")
    } else {
      // non-compact
      individual-citations.map(x => if type(x) == array { x.at(1) } else { x }).join(citation-separator)
    }

    if form != "n" {
      format-brackets(joined)
    } else {
      joined
    }
  }

  let global-label-generator(start-index, references, format-string: "{}") = {
    let number = start-index
    let labels = ()
    for reference in references {
      let shorthand = fd(reference, "shorthand", (:))
      if shorthand != none {
        labels.push(((kind: "shorthand", value: shorthand), shorthand))
      } else {
        number += 1
        labels.push(((kind: "number", index: number, format-string: format-string), str(number)))
      }
    }
    (labels, number)
  }

  let reference-label(index, reference) = {
    let label-data = reference.style
    if label-data.kind == "shorthand" {
      [[#label-data.value]]
    } else {
      let index = label-data.index
      let format-string = label-data.format-string
      let formatted = strfmt(format-string, index)
      [[#formatted]]
    }
  }

  ("format-citation": list-formatter, "global-label-generator": global-label-generator, "reference-label": reference-label)
}
