#import "/lib.typ": default-format-calendar-date
#import "/src/bibstrings.typ": default-long-bibstring

#let format(datetime, style: "iso", suppressed-fields: (:)) = default-format-calendar-date(
  datetime,
  "date",
  (
    bibstring: default-long-bibstring,
    suppressed-fields: suppressed-fields,
  ),
  style,
)

// ISO style

// Ordinary dates at each supported precision.
#assert.eq("2024", format((year: 2024)))
#assert.eq("2024-03", format((year: 2024, month: 3)))
#assert.eq("2024-03-14", format((year: 2024, month: 3, day: 14)))
#assert.eq("2024-02-29", format((year: 2024, month: 2, day: 29)))

// Years, months, and days are zero-padded to their ISO widths.
#assert.eq("0009", format((year: 9)))
#assert.eq("0009-01-01", format((year: 9, month: 1, day: 1)))
#assert.eq("0009-09-09", format((year: 9, month: 9, day: 9)))
#assert.eq("0010-10-10", format((year: 10, month: 10, day: 10)))

// The boundaries of the four-digit year range do not gain a sign.
#assert.eq("0001", format((year: 1)))
#assert.eq("9999-12-31", format((year: 9999, month: 12, day: 31)))

// ISO year numbering includes year zero: 0000 is 1 BCE and -0001 is 2 BCE.
#assert.eq("0000", format((year: 0)))
#assert.eq("0000-01-01", format((year: 0, month: 1, day: 1)))
#assert.eq("-0001", format((year: -1)))
#assert.eq("-0001-12-31", format((year: -1, month: 12, day: 31)))

// Negative years retain four year digits at every supported precision.
#assert.eq("-0009", format((year: -9)))
#assert.eq("-0010", format((year: -10)))
#assert.eq("-0031-07", format((year: -31, month: 7)))
#assert.eq("-0031-07-04", format((year: -31, month: 7, day: 4)))
#assert.eq("-0999", format((year: -999)))
#assert.eq("-1000", format((year: -1000)))
#assert.eq("-9999-12-31", format((year: -9999, month: 12, day: 31)))

// Suppressing a day lowers the precision to a month; suppressing a month also
// suppresses its dependent day.
#let full-date = (year: 2024, month: 3, day: 14)
#assert.eq("2024-03", format(full-date, suppressed-fields: (day: true)))
#assert.eq("2024", format(full-date, suppressed-fields: (month: true)))
#assert.eq(
  "2024",
  format(full-date, suppressed-fields: (month: true, day: true)),
)

// Long style

// Ordinary dates use localized month names and day-month-year order.
#assert.eq("2024", format((year: 2024), style: "long"))
#assert.eq("March 2024", format((year: 2024, month: 3), style: "long"))
#assert.eq(
  "14 March 2024",
  format((year: 2024, month: 3, day: 14), style: "long"),
)

// Long dates render astronomical year zero and negative years as BCE years.
#assert.eq("1 BCE", format((year: 0), style: "long"))
#assert.eq("January 1 BCE", format((year: 0, month: 1), style: "long"))
#assert.eq(
  "1 January 1 BCE",
  format((year: 0, month: 1, day: 1), style: "long"),
)
#assert.eq("2 BCE", format((year: -1), style: "long"))
#assert.eq("July 32 BCE", format((year: -31, month: 7), style: "long"))
#assert.eq(
  "4 July 32 BCE",
  format((year: -31, month: 7, day: 4), style: "long"),
)

// Field suppression lowers the displayed precision.
#assert.eq(
  "March 2024",
  format(full-date, style: "long", suppressed-fields: (day: true)),
)
#assert.eq(
  "2024",
  format(full-date, style: "long", suppressed-fields: (month: true)),
)

// Short style

// Ordinary short dates are numeric but do not pad the year.
#assert.eq("2024", format((year: 2024), style: "short"))
#assert.eq("2024-03", format((year: 2024, month: 3), style: "short"))
#assert.eq(
  "2024-03-14",
  format((year: 2024, month: 3, day: 14), style: "short"),
)
#assert.eq("9", format((year: 9), style: "short"))
#assert.eq(
  "9-01-01",
  format((year: 9, month: 1, day: 1), style: "short"),
)

// At year precision, short dates use the human-readable BCE form. With a
// month or day, they retain the numeric year with Typst's Unicode minus sign.
#assert.eq("1 BCE", format((year: 0), style: "short"))
#assert.eq("0-01", format((year: 0, month: 1), style: "short"))
#assert.eq("2 BCE", format((year: -1), style: "short"))
#assert.eq("−31-07", format((year: -31, month: 7), style: "short"))
#assert.eq(
  "−31-07-04",
  format((year: -31, month: 7, day: 4), style: "short"),
)

// Field suppression can cross from signed numeric output to BCE output.
#assert.eq(
  "2024-03",
  format(full-date, style: "short", suppressed-fields: (day: true)),
)
#assert.eq(
  "32 BCE",
  format(
    (year: -31, month: 7, day: 4),
    style: "short",
    suppressed-fields: (month: true),
  ),
)
