#let release = read("release.txt").trim()
#let current = sys.inputs.at("edition")
#let development = current == "dev"
#let assets = sys.inputs.at("assets")
#let edition = if development { "Development" } else { "v" + current }
#set document(title: "Pergamon · " + edition + " · Bibliography management for Typst")
#let el = html.elem
#let pkg = toml("../typst.toml").package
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
        #for version in sys.inputs.at("versions").split(",") {
          let path = if version == release { "index.html" } else { version + "/index.html" }
          let name = if version == "dev" { "Development" } else { "Release " + version }
          el("a", attrs: (href: assets + path, aria-current: if version == current { "page" } else { "false" }), name)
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
      #el("small")[#if development { [Unreleased development manual] } else { [Typst package manual · v#current] }]
      #el("h1")[Pergamon]
      #el("p")[BibLaTeX-inspired bibliography management for Typst]
      #el("a", attrs: (href: "#try-first"))[Try a live example ↓]
      #el("a", attrs: (href: "#print-bibliography"))[Explore the API →]
    ]
    #el("div", attrs: (id: "manual-content"))
  ]
  #el("aside", attrs: (aria-label: "In this chapter"))
]
