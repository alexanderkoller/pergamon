#let release = read("release.txt").trim()
#let development = sys.inputs.at("edition", default: "dev") == "dev"
#let assets = if development { "../" } else { "" }
#let edition = if development { "Development" } else { "v" + release }
#set document(title: "Pergamon · " + edition + " · Bibliography management for Typst")
#show v: none
#show h: none
#show align: it => it.body
#show place: none
#let el = html.elem
#let pkg = toml("../typst.toml").package
#if not development {
  assert.eq(pkg.version, release, message: "Release tag and package version disagree")
}
#show link: it => {
  let prefix = pkg.repository + "/blob/"
  if not development and type(it.dest) == str and it.dest.starts-with(prefix + "main/") {
    link(it.dest.replace(prefix + "main/", prefix + release + "/"), it.body)
  } else { it }
}
#el("link", attrs: (rel: "icon", href: assets + "library.svg"))
#el("link", attrs: (
  rel: "preload",
  href: assets + "fonts/LibertinusSerif-Regular.otf",
  "as": "font",
  type: "font/otf",
  crossorigin: "anonymous",
))
#el("link", attrs: (rel: "stylesheet", href: assets + "manual.css"))
#el("script", attrs: (src: assets + "manual.js", defer: ""))
#el("header")[
  #el("div")[
    #el("button", attrs: (id: "menu", aria-label: "Toggle navigation", aria-expanded: "false", aria-controls: "navigation"))[☰]
    #el("a", attrs: (class: "brand", href: "#top"))[Pergamon]
    #el("details", attrs: (class: "version"))[
      #el("summary", attrs: (aria-label: "Documentation version: " + edition))[#edition]
      #el("section", attrs: (aria-label: "Documentation versions"))[
        #for (name, path, selected) in (
          ("Release " + release, "index.html", not development),
          ("Development", "dev/index.html", development),
        ) {
          el("a", attrs: (href: assets + path, aria-current: if selected { "page" } else { "false" }), name)
        }
      ]
    ]
    #el("a", attrs: (href: "#introduction"))[Guide]
    #el("a", attrs: (href: "#detailed-documentation"))[API reference]
    #el("a", attrs: (href: "pergamon.pdf"))[PDF ↗]
    #el("a", attrs: (href: pkg.repository))[GitHub ↗]
  ]
]
#el("div", attrs: (id: "layout"))[
  #el("nav", attrs: (id: "navigation", aria-label: "Manual"))[
    #el("input", attrs: (type: "search", placeholder: "Search sections…", aria-label: "Search sections and API"))
    #el("div", attrs: (id: "chapters"))
  ]
  #el("main")[
    #el("div", attrs: (id: "top"))[
      #el("small")[#if development { [Unreleased development manual] } else { [Typst package manual · v#release] }]
      #el("h1")[Pergamon]
      #el("p")[BibLaTeX-inspired bibliography management for Typst]
      #el("a", attrs: (href: "#try-first"))[Try a live example ↓]
      #el("a", attrs: (href: "#print-bibliography"))[Explore the API →]
    ]
    #include "../pergamon.typ"
  ]
  #el("aside", attrs: (aria-label: "In this chapter"))
]
