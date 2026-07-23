#import "/lib.typ": (
  default-format-date,
  default-format-date-approximate,
  default-format-date-era,
  default-format-date-range,
  default-format-date-uncertain,
  default-format-datetime,
)
#import "/src/bibstrings.typ": default-long-bibstring

#let options = (
  bibstring: default-long-bibstring,
  suppressed-fields: (:),
  show-date-times: false,
  show-date-seconds: false,
  show-date-timezones: false,
)

#let datetime-options(
  times: false,
  seconds: false,
  timezones: false,
) = options + (
  show-date-times: times,
  show-date-seconds: seconds,
  show-date-timezones: timezones,
)

#let parsed-date(
  kind: "at",
  start: none,
  end: none,
  approximate: false,
  uncertain: false,
) = (
  kind: kind,
  start: start,
  end: end,
  approximate: approximate,
  uncertain: uncertain,
)

// Era formatting

#assert.eq("2024", default-format-date-era(2024, "date", options))
#assert.eq("1", default-format-date-era(1, "date", options))
#assert.eq("1 BCE", default-format-date-era(0, "date", options))
#assert.eq("2 BCE", default-format-date-era(-1, "date", options))
#assert.eq("32 BCE", default-format-date-era(-31, "date", options))

// Date-time formatting

#let noon = (
  year: 2024,
  month: 3,
  day: 14,
  time: (hour: 12, minute: 30, second: 45),
)
#assert.eq("14 March 2024", default-format-datetime(noon, "date", options))
#assert.eq("2024-03-14", default-format-datetime(noon, "urldate", options))
#assert.eq(
  "14 March 2024 12:30",
  default-format-datetime(noon, "date", datetime-options(times: true)),
)
#assert.eq(
  "14 March 2024 12:30:45",
  default-format-datetime(
    noon,
    "date",
    datetime-options(times: true, seconds: true),
  ),
)
#assert.eq(
  "2024-03-14 12:30:45",
  default-format-datetime(
    noon,
    "urldate",
    datetime-options(times: true, seconds: true),
  ),
)

// Time components, seconds, and offsets are independently optional.
#let utc = noon + (
  time: noon.time + (offset: (kind: "utc")),
)
#assert.eq(
  "14 March 2024 12:30Z",
  default-format-datetime(
    utc,
    "date",
    datetime-options(times: true, timezones: true),
  ),
)
#assert.eq(
  "14 March 2024 12:30",
  default-format-datetime(utc, "date", datetime-options(times: true)),
)

#let east = noon + (
  time: noon.time + (
    offset: (
      kind: "offset",
      positive: true,
      hours: 2,
      minutes: 5,
    ),
  ),
)
#assert.eq(
  "14 March 2024 12:30:45+02:05",
  default-format-datetime(
    east,
    "date",
    datetime-options(times: true, seconds: true, timezones: true),
  ),
)

#let west = noon + (
  time: noon.time + (
    offset: (
      kind: "offset",
      positive: false,
      hours: 7,
      minutes: 30,
    ),
  ),
)
#assert.eq(
  "14 March 2024 12:30-07:30",
  default-format-datetime(
    west,
    "date",
    datetime-options(times: true, timezones: true),
  ),
)

#let padded-time = (
  year: 9,
  month: 1,
  day: 2,
  time: (hour: 1, minute: 2, second: 3),
)
#assert.eq(
  "9-01-02 01:02:03",
  default-format-datetime(
    padded-time,
    "urldate",
    datetime-options(times: true, seconds: true),
  ),
)

// Range formatting

#let march-14 = (year: 2024, month: 3, day: 14)
#let march-20 = (year: 2024, month: 3, day: 20)
#assert.eq(
  "14 March 2024–20 March 2024",
  default-format-date-range(march-14, march-20, "date", options),
)
#assert.eq(
  "2024-03-14–2024-03-20",
  default-format-date-range(march-14, march-20, "urldate", options),
)
#assert.eq(
  "14 March 2024–",
  default-format-date-range(march-14, none, "date", options),
)
#assert.eq(
  "–20 March 2024",
  default-format-date-range(none, march-20, "date", options),
)
#assert.eq(
  "no date",
  default-format-date-range(none, none, "date", options),
)

// Approximate and uncertain markers

#assert.eq(
  "ca. 2024",
  default-format-date-approximate("2024", "date", options),
)
#assert.eq(
  "2024?",
  default-format-date-uncertain("2024", "date", options),
)
#assert.eq(
  "ca. 2024?",
  default-format-date-uncertain(
    default-format-date-approximate("2024", "date", options),
    "date",
    options,
  ),
)

// Parsed date formatting

#let format-date(date, field-name: "date", custom-options: options) = {
  default-format-date(date, (:), field-name, custom-options)
}

#assert.eq(none, format-date(none))
#assert.eq("no date", format-date(parsed-date()))
#assert.eq(
  "14 March 2024",
  format-date(parsed-date(start: march-14)),
)
#assert.eq(
  "2024-03-14",
  format-date(parsed-date(start: march-14), field-name: "urldate"),
)
#assert.eq(
  "after 14 March 2024",
  format-date(parsed-date(kind: "after", start: march-14)),
)
#assert.eq("no date", format-date(parsed-date(kind: "after")))
#assert.eq(
  "before 20 March 2024",
  format-date(parsed-date(kind: "before", end: march-20)),
)
#assert.eq("no date", format-date(parsed-date(kind: "before")))
#assert.eq(
  "14 March 2024–20 March 2024",
  format-date(parsed-date(kind: "between", start: march-14, end: march-20)),
)
#assert.eq(
  "14 March 2024–",
  format-date(parsed-date(kind: "between", start: march-14)),
)
#assert.eq(
  "–20 March 2024",
  format-date(parsed-date(kind: "between", end: march-20)),
)
#assert.eq("no date", format-date(parsed-date(kind: "between")))
#assert.eq("no date", format-date(parsed-date(kind: "unsupported")))

// Approximation is applied before uncertainty.
#assert.eq(
  "ca. 14 March 2024",
  format-date(parsed-date(start: march-14, approximate: true)),
)
#assert.eq(
  "14 March 2024?",
  format-date(parsed-date(start: march-14, uncertain: true)),
)
#assert.eq(
  "ca. 14 March 2024?",
  format-date(
    parsed-date(
      start: march-14,
      approximate: true,
      uncertain: true,
    ),
  ),
)

// Options continue through the top-level formatter to nested date-times.
#assert.eq(
  "14 March 2024 12:30:45",
  format-date(
    parsed-date(start: noon),
    custom-options: datetime-options(times: true, seconds: true),
  ),
)
