const main = document.querySelector("main");
const script = document.currentScript;
const shared = new URL(".", script.src);
if (script.dataset.playground === "true" && main.querySelector("[data-example]")) {
  import(new URL("runtime/play.js", shared));
}

// Every edition reads the current catalog, including already published pages.
const versions = document.querySelector(".version");
if (versions) {
  const current = versions.dataset.edition;
  const root = new URL("../", shared);
  const edition = new URL(".", document.querySelector(".guide-link").href);
  // The catalog stores filesystem names, while pathname is percent-encoded.
  let relative = location.pathname.slice(edition.pathname.length);
  try {
    relative = decodeURIComponent(relative);
  } catch {
    // A malformed escape should not disable navigation and the editor.
  }
  const route = relative.endsWith("/") ? relative + "index.html" : relative;
  const menu = versions.querySelector("section");
  const selected = menu.querySelector("a");
  selected.onclick = event => {
    event.preventDefault();
    versions.open = false;
  };
  document.addEventListener("click", event => {
    if (!versions.contains(event.target)) versions.open = false;
  });
  versions.onkeydown = event => {
    if (event.key === "Escape") {
      versions.open = false;
      versions.querySelector("summary").focus();
    }
  };
  fetch(new URL("versions.json", shared), {cache: "no-cache"})
    .then(response => response.json())
    .then(({versions: editions, pages}) => {
      menu.replaceChildren(...editions.map(name => {
        if (name === current) return selected;
        const paths = pages[name];
        const target = paths.includes(route) ? route :
          route.startsWith("api/") && paths.includes("api/index.html") ? "api/index.html" : "index.html";
        const a = document.createElement("a");
        a.textContent = name === "dev" ? "Development" : "v" + name;
        a.href = new URL(name + "/" + target.split("/").map(encodeURIComponent).join("/"), root);
        a.dataset.samePage = String(target === (route || "index.html"));
        return a;
      }));
      syncVersions();
    })
    .catch(error => console.error("Could not load documentation versions", error));
}

function syncVersions() {
  if (!versions) return;
  for (const link of versions.querySelectorAll('a[data-same-page="true"]')) {
    link.hash = scrollY > 10 && active ? active.slug : "";
  }
}

const header = document.querySelector(".site-header");
const nav = document.querySelector("nav");
const links = document.querySelector("#links");
const outline = document.querySelector("aside");
const search = nav.querySelector("input");
const menu = document.getElementById("menu");
const section = document.getElementById("layout").dataset.section;
const guide = section === "guide";
const chapters = guide ? document.createElement("div") : links;
chapters.id = "chapters";
chapters.classList.add("chapters");
if (guide) {
  links.before(chapters);
  chapters.append(links);
} else {
  document.body.classList.add("api");
}


function anchor(heading, i) {
  if (!heading.id) {
    let id = "section-" + i;
    while (document.getElementById(id)) id += "-";
    heading.id = id;
  }
  const a = document.createElement("a");
  a.href = "#" + heading.id;
  a.textContent = heading.textContent;
  if (heading.matches("h4,h5,h6")) a.className = "minor";
  return a;
}

function element(doc, tag, text, cls) {
  const node = doc.createElement(tag)
  if (text) node.textContent = text
  if (cls) node.className = cls
  return node
}

// Tidy already supplies the types, links and syntax-highlighted defaults.
// Move them beside the corresponding names without parsing Typst expressions.
function layoutSymbol(section) {
  const doc = section.ownerDocument
  const head = element(doc, 'div', '', 'api-heading')
  const title = section.querySelector('h4')
  if (!title) return
  const heading = element(doc, 'h1')
  heading.append(...title.childNodes)
  heading.className = title.className
  heading.id = title.id || 'description'
  title.replaceWith(heading)
  head.append(heading)
  section.prepend(head)
  // Use the manual's copyable code blocks instead of paged line numbers.
  for (const block of section.querySelectorAll('.zebraw-code-block')) {
    const lines = [...block.querySelectorAll('.zebraw-code-line')]
    if (!lines.length) continue
    const pre = element(doc, 'pre')
    const code = element(doc, 'code', lines.map(line => line.textContent).join('\n'))
    code.dataset.lang = 'typ'
    pre.append(code)
    block.replaceWith(pre)
  }
  const signature = section.querySelector('.signature')
  if (!signature) return
  const result = signature.lastChild?.textContent.trim() || ''
  if (result.startsWith('→')) {
    head.append(element(doc, 'span', result, 'returns'))
    signature.lastChild.remove()
  }
  // Retain every argument, including those without a description block.
  const parameterHeader = signature.parentElement
  head.after(signature)
  const parameters = [...section.querySelectorAll('.parameter')]
  for (const [i, arg] of parameters.entries()) {
    const old = arg.querySelector('h6')
    const type = old.nextElementSibling
    const label = element(doc, 'h2')
    label.append(...old.childNodes)
    const id = old.id || 'parameter-' + i
    label.className = old.className
    label.id = id
    old.replaceWith(label)
    const meta = element(doc, 'div', '', 'param-heading')
    meta.append(label)
    if (type?.matches('p') && type.firstElementChild?.matches('code:only-child') &&
        type.textContent === type.firstElementChild.textContent) {
      meta.append(element(doc, 'span', type.textContent, 'param-type'))
      type.remove()
    }
    const last = arg.lastElementChild
    if (last?.textContent.startsWith('Default: ') && last.querySelector('code')) {
      const value = last.querySelector('code')
      last.remove()
      const long = value.textContent.length > 45 || value.querySelector('br')
      const box = element(doc, 'div', '', long ? 'param-default long' : 'param-default')
      box.append(element(doc, 'small', long ? 'Default value' : 'Default'), value)
      const parent = long ? arg : meta
      parent.append(box)
    }
    arg.prepend(meta)
  }
  if (parameters.length) {
    const title = parameterHeader.querySelector('h5')
    if (title) title.classList.add('param-label')
  } else {
    parameterHeader.remove()
  }
}

// Preserve Typst's numbering and link targets in both navigation panes.
const entries = [];
const localTitle = document.createElement("small");
localTitle.textContent = outline.getAttribute("aria-label");
outline.append(localTitle);
if (guide) {
  let chapter;
  for (const h of main.querySelectorAll("h2,h3,h4,h5,h6")) {
    const a = anchor(h, entries.length);
    if (!chapter || h.matches("h2")) {
      const group = document.createElement("div");
      group.className = "chapter-group";
      links.before(group);
      chapter = { group, items: [] };
      a.className = "chapter";
    }
    chapter.group.append(a);
    const local = a.cloneNode(true);
    chapter.items.push(local);
    entries.push({ h, a, chapter, local });
  }
} else {
  if (section === "symbol") {
    const symbol = main.querySelector("section.function,section.variable");
    if (symbol) layoutSymbol(symbol);
  }
  for (const h of main.querySelectorAll("h1,h2,h3,h4,h5,h6")) {
    const local = anchor(h, entries.length);
    local.className = h.closest(".param-heading") ? "minor" : "chapter";
    outline.append(local);
    entries.push({ h, local });
  }
}
if (!entries.length) {
  const title = main.querySelector("h1");
  if (title) outline.append(anchor(title, 0));
}

function selectLink(container, a, type = "location") {
  container.querySelector("[aria-current]")?.removeAttribute("aria-current");
  if (!a) return;
  a.setAttribute("aria-current", type);
  if (container === outline && matchMedia("(max-width: 820px)").matches) {
    if (a.offsetLeft < outline.scrollLeft || a.offsetLeft + a.offsetWidth > outline.scrollLeft + outline.clientWidth)
      outline.scrollLeft = a.offsetLeft;
    return;
  }
  const bounds = container.getBoundingClientRect();
  const item = a.getBoundingClientRect();
  if (container.clientHeight && (item.top < bounds.top || item.bottom > bounds.bottom))
    container.scrollTop += item.top - bounds.top;
}

if (!guide) {
  const page = path => path.replace(/index\.html$/, "");
  const current = [...links.querySelectorAll(":scope > a")].find(a => page(a.pathname) === page(location.pathname));
  selectLink(links, current, "page");
}

// Keep native Typst link destinations, using heading names across editions
// where automatic loc-* identifiers can change after inserting a section.
const bySlug = new Map();
for (const entry of entries) {
  const base = entry.h.textContent.replace(/^\d+(?:\.\d+)*\s+/, "")
    .toLowerCase().replace(/[^\p{L}\p{N}]+/gu, "-").replace(/^-|-$/g, "");
  let slug = base;
  for (let i = 2; bySlug.has(slug); i++) slug = base + "-" + i;
  entry.slug = /^(loc|section)-\d+$/.test(entry.h.id) ? slug : entry.h.id || slug;
  bySlug.set(slug, entry.h);
}
let active;
function update() {
  const atEnd = scrollY > 0 && innerHeight + scrollY >= document.documentElement.scrollHeight - 2;
  // Several anchors near the bottom can share the same scroll position.
  // Keep the requested heading selected while it is visible there.
  const target = atEnd && main.querySelector(":target");
  const headerBottom = header.getBoundingClientRect().bottom;
  const current = atEnd ? entries.find(e => e.h === target &&
    e.h.getBoundingClientRect().top >= outline.getBoundingClientRect().top) || entries.at(-1) :
    entries.findLast(e => e.h.getBoundingClientRect().top <= headerBottom + (innerWidth <= 820 ? 61 : 47)) || entries[0];
  if (!current || current === active) return;
  if (guide) {
    if (current.chapter !== active?.chapter) {
      outline.replaceChildren(localTitle, ...current.chapter.items);
      outline.scrollTop = 0;
    }
    if (!search.value && !search.matches(":focus")) selectLink(chapters, current.a);
  }
  selectLink(outline, current.local);
  active = current;
  syncVersions();
}
window.addEventListener("scroll", update, { passive: true });
window.addEventListener("hashchange", update);
update();

function toggleMenu(open) {
  document.body.classList.toggle("open", open);
  menu.setAttribute("aria-expanded", String(open));
  if (open && guide && active) selectLink(chapters, active.a);
}
function filter() {
  const query = search.value.trim().toLowerCase();
  nav.classList.toggle("filtered", !!query);
  for (const a of nav.querySelectorAll("a"))
    a.hidden = !a.textContent.toLowerCase().includes(query);
  chapters.scrollTop = 0;
}
function closeMenu() {
  toggleMenu(false);
  if (search.value) {
    search.value = "";
    filter();
    if (guide && active) selectLink(chapters, active.a);
  }
  search.blur();
}
menu.onclick = () => document.body.classList.contains("open") ? closeMenu() : toggleMenu(true);
document.addEventListener("click", event => {
  if (document.body.classList.contains("open") && !nav.contains(event.target) && !menu.contains(event.target))
    closeMenu();
});
nav.onclick = e => { if (e.target.closest("a")) closeMenu(); };
search.oninput = filter;
document.addEventListener("keydown", e => {
  if (e.target.closest(".playground")) return;
  if ((e.ctrlKey || e.metaKey) && e.key === "k") {
    e.preventDefault();
    toggleMenu(true);
    search.focus();
  }
  if (e.key === "Escape") closeMenu();
  if (e.key === "Enter" && e.target === search)
    [...nav.querySelectorAll("a")].find(a => a.getClientRects().length)?.click();
});
// Translate Typst's native HTML palette into themeable syntax classes.
// Leave unfamiliar colors intact for custom highlighters.
const syntaxColors = new Map([
  ["#4b69c6", "function"], ["#198810", "string"], ["#d73948", "keyword"],
  ["#8b41b1", "variable"], ["#b60157", "number"], ["#74747c", "comment"],
  ["#1d6c76", "symbol"],
]);
for (const code of main.querySelectorAll("pre > code")) {
  for (const span of code.querySelectorAll("span[style]")) {
    const color = span.getAttribute("style").match(/color:\s*(#[0-9a-f]{6})\b/i)?.[1];
    const token = syntaxColors.get(color?.toLowerCase());
    if (token) {
      span.classList.add("syntax-" + token);
      span.style.removeProperty("color");
    }
  }
  // Give wrapped calls a break before their arguments, preserving copied text.
  for (const node of Array.from(code.childNodes)) {
    if (node.nodeType !== Node.TEXT_NODE || !node.data.includes("(")) continue;
    const parts = node.data.split("(");
    node.replaceWith(
      ...parts.flatMap((part, i) =>
        i ? ["(", document.createElement("wbr"), part] : [part],
      ),
    );
  }
  const frame = document.createElement("div");
  frame.className = "listing";
  const bar = document.createElement("div");
  bar.textContent =
    { typ: "Typst", typc: "Typst", json: "JSON" }[code.dataset.lang] ||
    code.dataset.lang ||
    "Code";
  const copy = document.createElement("button");
  copy.textContent = "Copy";
  copy.onclick = async () => {
    try {
      await navigator.clipboard.writeText(code.textContent);
      copy.textContent = "Copied";
    } catch {
      window.getSelection().selectAllChildren(code);
      copy.textContent = "Selected";
    }
    setTimeout(() => (copy.textContent = "Copy"), 1600);
  };
  bar.append(copy);
  const pre = code.parentElement;
  pre.replaceWith(frame);
  frame.append(bar, pre);
}
for (const table of main.querySelectorAll("table")) {
  const scroller = document.createElement("div");
  scroller.className = "table";
  table.replaceWith(scroller);
  scroller.append(table);
}
document.fonts.ready.then(() => {
  if (location.hash)
    (document.getElementById(decodeURIComponent(location.hash.slice(1))) ||
      bySlug.get(decodeURIComponent(location.hash.slice(1))))?.scrollIntoView();
  update();
});

