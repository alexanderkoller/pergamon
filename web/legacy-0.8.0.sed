1,/^#let dev = pergamon-dev$/ {
/^#let dev = pergamon-dev$/a\
#import "web/manual.typ" as manual\
#let zebraw = manual.listing.with(zebraw)
}
1,/^#outline(depth: 2)$/ {
  /^#align(center)\[$/,/^\]$/d
}
/^#outline(depth: 2)$/d
s/^  box(stroke: 1pt, inset: 6pt)\[$/  manual.preview[/
s/style: tidy\.styles\.default/style: manual.web-style/g
