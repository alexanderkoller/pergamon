#let month-bibstring-keys = (
  "january", "february", "march", "april", "may", "june",
  "july", "august", "september", "october", "november", "december"
)

// Moves Citegeist's parsed dates into the reference's `parsed` dictionary.
//
// -> dictionary
#let preprocess-reference-dates(reference) = {
  let parsed = (:) + reference.at("parsed", default: (:))
  let parsed-dates = reference.at("parsed_dates", default: none)
  if parsed-dates != none {
    for (field, date) in parsed-dates {
      parsed.insert(field, date)
    }
  }

  let ret = reference + (parsed: parsed)
  ret.remove("parsed_dates")
  ret
}

// Looks up a parsed date on a reference, respecting field suppression.
//
// The `field` argument is the raw BibLaTeX field name, such as `date` or
// `origdate`. The corresponding parsed value is read from `reference.parsed`.
//
// -> dictionary | none
#let get-date(reference, field, options: (:)) = {
  let field = lower(field)
  if field in options.at("suppressed-fields", default: ()) {
    none
  } else {
    reference.at("parsed", default: (:)).at(field, default: none)
  }
}

// Returns the start date-time dictionary of a parsed date, if it has one.
#let date-start(date) = {
  date.at("start", default: none)
}

// Returns the end date-time dictionary of a parsed date, if it has one.
#let date-end(date) = {
  date.at("end", default: none)
}

// Returns the first available year from a parsed date's start or end date-time.
#let date-year(date) = {
  let start = date-start(date)
  if start != none {
    start.year
  } else {
    let end = date-end(date)
    if end != none {
      end.year
    } else {
      none
    }
  }
}

// Checks whether the publication date is defined in this reference dict.
#let is-year-defined(reference) = {
  let date = get-date(reference, "date")
  date != none and date-year(date) != none
}

// Both year and calendar sorting use the start of the publication interval.
#let sorting-date(reference) = {
  let date = get-date(reference, "date")
  if date != none { date-start(date) }
}

// Builds a sortable publication-date key from year, month, and day.
#let date-sort-key(reference, reversed: false) = {
  let start = sorting-date(reference)

  let parts = ("year", "month", "day").map(field => {
    let value = if start != none { start.at(field, default: 0) } else { 0 }
    if value == none {
      value = 0
    }
    if reversed {
      -value
    } else {
      value
    }
  })

  parts
}

// Pads small positive integers to two digits for numeric date/time output.
#let pad2(value) = {
  if value < 10 {
    "0" + str(value)
  } else {
    str(value)
  }
}

// Formats a numeric year in signed four-digit ISO-style form.
#let format-signed-year(year) = {
  let sign = if year < 0 { "-" } else { "" }
  let digits = str(calc.abs(year))
  while digits.len() < 4 {
    digits = "0" + digits
  }
  sign + digits
}

/// Formats a year for human-readable output, converting years before 1 CE to BCE.
///
/// -> str
#let default-format-date-era(
  /// Astronomical year. Zero denotes 1 BCE.
  /// -> int
  year,
  /// Name of the date field, such as `date` or `urldate`.
  /// -> str
  field-name,
  /// Formatting options supplied to the date formatter.
  /// -> dictionary
  options,
) = {
  if year < 1 {
    str(1 - year) + " BCE"
  } else {
    str(year)
  }
}

// Formats a year using either ISO signed-year output or the default era formatter.
#let format-year(year, field-name, options, style) = {
  if style == "iso" {
    format-signed-year(year)
  } else {
    default-format-date-era(year, field-name, options)
  }
}

/// Formats only the calendar-date part of a date-time dictionary.
///
/// -> str
#let default-format-calendar-date(
  /// Parsed date-time with a year and optional month, day, and time.
  /// -> dictionary
  datetime,
  /// Name of the date field, such as `date` or `urldate`.
  /// -> str
  field-name,
  /// Formatting options supplied to the date formatter.
  /// -> dictionary
  options,
  /// Calendar style, one of `"long"`, `"short"`, or `"iso"`.
  /// -> str
  style,
) = {
  let year = format-year(datetime.year, field-name, options, style)
  let month = datetime.at("month", default: none)
  let day = datetime.at("day", default: none)
  if "month" in options.suppressed-fields {
    month = none
    day = none
  } else if "day" in options.suppressed-fields {
    day = none
  }

  if style == "iso" {
    if month != none and day != none {
      format-signed-year(datetime.year) + "-" + pad2(month) + "-" + pad2(day)
    } else if month != none {
      format-signed-year(datetime.year) + "-" + pad2(month)
    } else {
      format-signed-year(datetime.year)
    }
  } else if style == "short" {
    if month != none and day != none {
      str(datetime.year) + "-" + pad2(month) + "-" + pad2(day)
    } else if month != none {
      str(datetime.year) + "-" + pad2(month)
    } else {
      year
    }
  } else {
    let month-str = if month != none {
      options.bibstring.at(month-bibstring-keys.at(month - 1))
    } else {
      none
    }

    if day != none and month-str != none {
      str(day) + " " + month-str + " " + year
    } else if month-str != none {
      month-str + " " + year
    } else {
      year
    }
  }
}

// Formats a nested time-of-day dictionary.
#let default-format-time(time, options) = {
  let ret = pad2(time.hour) + ":" + pad2(time.minute)

  if options.at("show-date-seconds", default: false) {
    ret += ":" + pad2(time.second)
  }

  if options.at("show-date-timezones", default: false) {
    let offset = time.at("offset", default: none)
    if offset != none and offset.kind == "utc" {
      ret += "Z"
    } else if offset != none and offset.kind == "offset" {
      let sign = if offset.positive { "+" } else { "-" }
      ret += sign + pad2(offset.hours) + ":" + pad2(offset.minutes)
    }
  }

  ret
}

/// Formats a date-time dictionary, adding its nested time-of-day when requested.
///
/// -> str
#let default-format-datetime(
  /// Parsed date-time with a year and optional month, day, and time.
  /// -> dictionary
  datetime,
  /// Name of the date field, such as `date` or `urldate`.
  /// -> str
  field-name,
  /// Formatting options supplied to the date formatter.
  /// -> dictionary
  options,
) = {
  let style = if field-name == "urldate" { "short" } else { "long" }
  let ret = default-format-calendar-date(datetime, field-name, options, style)
  let time = datetime.at("time", default: none)

  if time != none and options.at("show-date-times", default: false) {
    ret + " " + default-format-time(time, options)
  } else {
    ret
  }
}

/// Formats a parsed date range, including open-ended ranges.
///
/// -> str
#let default-format-date-range(
  /// First date-time, or `none` for an open start.
  /// -> dictionary | none
  start,
  /// Last date-time, or `none` for an open end.
  /// -> dictionary | none
  end,
  /// Name of the date field, such as `date` or `urldate`.
  /// -> str
  field-name,
  /// Formatting options supplied to the date formatter.
  /// -> dictionary
  options,
) = {
  let sep = "–"
  let fmt = datetime => default-format-datetime(datetime, field-name, options)

  if start != none and end != none {
    fmt(start) + sep + fmt(end)
  } else if start != none {
    fmt(start) + sep
  } else if end != none {
    sep + fmt(end)
  } else {
    options.bibstring.nodate
  }
}

/// Marks an already-rendered date as uncertain.
///
/// -> str
#let default-format-date-uncertain(
  /// Date text to mark.
  /// -> str
  rendered,
  /// Name of the date field, such as `date` or `urldate`.
  /// -> str
  field-name,
  /// Formatting options supplied to the date formatter.
  /// -> dictionary
  options,
) = {
  rendered + "?"
}

/// Marks an already-rendered date as approximate.
///
/// -> str
#let default-format-date-approximate(
  /// Date text to mark.
  /// -> str
  rendered,
  /// Name of the date field, such as `date` or `urldate`.
  /// -> str
  field-name,
  /// Formatting options supplied to the date formatter.
  /// -> dictionary
  options,
) = {
  "ca. " + rendered
}

/// Formats a parsed date value, including kind, range, and approximate/uncertain markers.
///
/// -> str | none
#let default-format-date(
  /// Parsed date, or `none` when the field is absent.
  /// -> dictionary | none
  date,
  /// Reference containing the field.
  /// -> dictionary
  reference,
  /// Name of the date field, such as `date` or `urldate`.
  /// -> str
  field-name,
  /// Formatting options supplied to the date formatter.
  /// -> dictionary
  options,
) = {
  if date == none {
    return none
  }

  let kind = date.kind
  let start = date-start(date)
  let end = date-end(date)

  let rendered = if kind == "at" {
    if start == none {
      options.bibstring.nodate
    } else {
      default-format-datetime(start, field-name, options)
    }
  } else if kind == "after" {
    if start == none {
      options.bibstring.nodate
    } else {
      "after " + default-format-datetime(start, field-name, options)
    }
  } else if kind == "before" {
    if end == none {
      options.bibstring.nodate
    } else {
      "before " + default-format-datetime(end, field-name, options)
    }
  } else if kind == "between" {
    default-format-date-range(start, end, field-name, options)
  } else {
    options.bibstring.nodate
  }

  if date.approximate {
    rendered = default-format-date-approximate(rendered, field-name, options)
  }

  if date.uncertain {
    rendered = default-format-date-uncertain(rendered, field-name, options)
  }

  rendered
}
