#set document(title: "Pergamon · Bibliography management for Typst")
#show v: none
#show h: none
#show align: it => it.body
#show place: none
#let el = html.elem
#let pkg = toml("../typst.toml").package
#el("link", attrs: (rel: "stylesheet", href: "manual.css"))
#el("script", attrs: (src: "manual.js", defer: ""))
#el("header")[
  #el("div")[
    #el("button", attrs: (id: "menu", aria-label: "Toggle navigation", aria-expanded: "false", aria-controls: "navigation"))[☰]
    #el("a", attrs: (class: "brand", href: "#top"))[Pergamon]
    #el("span", attrs: (class: "version"))[v#pkg.version]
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
      #el("small")[Typst package manual]
      #el("h1")[Pergamon]
      #el("p")[BibLaTeX-inspired bibliography management for Typst]
      #el("a", attrs: (href: "#example"))[First example ↓]
      #el("a", attrs: (href: "#print-bibliography"))[Explore the API →]
    ]
    #include "../pergamon.typ"
  ]
  #el("aside", attrs: (aria-label: "In this chapter"))
]
