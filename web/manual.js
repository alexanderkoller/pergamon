const main = document.querySelector("main");
const chapters = document.querySelector("#chapters");
const outline = document.querySelector("aside");
const search = document.querySelector("nav input[type=search]");
const versions = document.querySelector(".version");
document.addEventListener("click", (event) => {
  if (!versions.contains(event.target)) versions.open = false;
});
versions.addEventListener("keydown", (event) => {
  if (event.key === "Escape") {
    versions.open = false;
    versions.querySelector("summary").focus();
  }
});
const api = document.body.classList.contains("api");
const bookmarks = document.querySelector("#api-bookmarks");
if (bookmarks) {
  const routes = JSON.parse(bookmarks.textContent);
  const redirect = () => {
    const id = location.hash.slice(1);
    if (!document.getElementById(id) && Object.hasOwn(routes, id))
      location.replace(routes[id]);
  };
  window.addEventListener("hashchange", redirect);
  window.addEventListener("DOMContentLoaded", redirect);
}

const entries = [];
let chapter, group;
if (api) {
  for (const a of outline.querySelectorAll("a")) {
    entries.push({ a, h: document.getElementById(a.hash.slice(1)) });
  }
  const current = chapters.querySelector('[aria-current="page"]');
  if (current && current.offsetTop > chapters.clientHeight - 60)
    chapters.scrollTop = Math.max(0, current.offsetTop - 120);
}
for (const h of api ? [] : main.querySelectorAll("h2, h3, h4, main > h5")) {
  const name = h.textContent.replace(/^\d+(?:\.\d+)* /, "");
  const slug = name
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/-$/, "");
  let id = slug;
  for (let n = 2; document.getElementById(id); n++) id = slug + "-" + n;
  if (h.id) {
    const anchor = document.createElement("span");
    anchor.id = h.id;
    h.prepend(anchor);
  }
  h.id = id;
  const a = document.createElement("a");
  a.href = "#" + id;
  a.textContent = name;
  if (h.matches("h2")) {
    chapter = { id, name, items: [] };
    group = document.createElement("div");
    chapters.append(group);
    a.className = "chapter";
  }
  group.append(a);
  if (h.matches("h4,h5")) a.className = "minor";
  const entry = { h, a, chapter };
  chapter.items.push(entry);
  entries.push(entry);
}
let active;
function update() {
  const atEnd = scrollY > 0 && innerHeight + scrollY >= document.documentElement.scrollHeight - 2;
  const current = api && atEnd ? entries.at(-1) :
    entries.findLast((e) => e.h.getBoundingClientRect().top <= 114) ||
    entries[0];
  // Keep the hero visible when switching at the top of the manual.
  const hash = scrollY < 10 ? "" : current.h.id;
  for (const link of versions.querySelectorAll("a")) {
    if (api && !link.dataset.samePage) continue;
    if (link.hash.slice(1) !== hash) link.hash = hash;
  }
  if (current === active) return;
  active?.a.removeAttribute("aria-current");
  current.a.setAttribute("aria-current", "location");
  if (api) {
    active = current;
    const y = current.a.getBoundingClientRect().top;
    if (y < 110 || y > innerHeight - 48) outline.scrollTop += y - 180;
    return;
  }
  if (!search.value && !search.matches(":focus")) {
    const target = current.a.matches(".minor")
      ? current.chapter.items[0].a
      : current.a;
    const nav = chapters.parentElement;
    const y = target.getBoundingClientRect().top;
    if (y < 130 || y > innerHeight - 60) nav.scrollTop += y - 180;
  }
  active = current;
  outline.replaceChildren();
  const label = document.createElement("small");
  const items = current.chapter.items;
  label.textContent = items.length > 1 ? "In this chapter" : "In this manual";
  outline.append(label);
  for (const e of items.length > 1
    ? items
    : entries.filter((x) => x.a.matches(".chapter"))) {
    outline.append(e.a.cloneNode(true));
  }
  const selected = outline.querySelector("[aria-current]");
  if (selected) outline.scrollTop = Math.max(0, selected.offsetTop - 140);
}
window.addEventListener("scroll", update, { passive: true });
const scrollPane = api ? chapters : chapters.parentElement;
const searchable = [...chapters.querySelectorAll("a")];
function filter() {
  const q = search.value.toLowerCase().trim();
  for (const a of searchable)
    a.hidden = !a.textContent.toLowerCase().includes(q);
  chapters.classList.toggle("filtered", !!q);
  scrollPane.scrollTop = 0;
}
search.oninput = filter;
const menu = document.querySelector("#menu");
function toggleMenu(open) {
  document.body.classList.toggle("open", open);
  menu.setAttribute("aria-expanded", String(open));
}
menu.onclick = () => toggleMenu(!document.body.classList.contains("open"));
chapters.onclick = (e) => {
  if (e.target.closest("a")) {
    toggleMenu(false);
    search.value = "";
    filter();
  }
};
document.onkeydown = (e) => {
  if (e.target.closest(".playground")) return;
  if ((e.ctrlKey || e.metaKey) && e.key === "k") {
    e.preventDefault();
    toggleMenu(true);
    scrollPane.scrollTop = 0;
    search.focus();
  }
  if (e.key === "Enter" && e.target === search) {
    searchable.find((a) => !a.hidden)?.click();
  }
  if (e.key === "Escape") {
    toggleMenu(false);
    search.value = "";
    filter();
    search.blur();
  }
};
for (const code of main.querySelectorAll("pre > code")) {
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
const edition = new URL(document.querySelector(".guide-link").href);
const archiveReader = new URL("runtime/gzip.js", document.currentScript.src);
async function loadFigures() {
  const slots = main.querySelectorAll("svg[data-illustration]");
  if (!slots.length) return;
  const { readJSON } = await import(archiveReader.href);
  const { symbols, figures } = await readJSON(new URL("illustrations.json.gz", edition));


  // Definitions must remain available when either responsive layout is hidden.
  const shared = document.createElementNS("http://www.w3.org/2000/svg", "svg");
  shared.setAttribute("aria-hidden", "true");
  shared.style.cssText = "position:absolute;width:0;height:0";
  shared.innerHTML = "<defs>" + symbols + "</defs>";
  main.prepend(shared);
  for (const slot of slots) {
    const figure = figures[slot.dataset.illustration];
    if (figure == null) throw Error("Missing illustration");
    slot.innerHTML = figure;
  }
}
loadFigures().catch((error) => {
  console.error(error);
  for (const slot of main.querySelectorAll("svg[data-illustration]")) {
    const link = document.createElement("a");
    link.href = new URL("pergamon.pdf", edition);
    link.textContent = "Illustration unavailable. Open the PDF.";
    slot.replaceWith(link);
  }
});

for (const svg of main.querySelectorAll("figure svg")) {
  svg.setAttribute("role", "img");
  svg.setAttribute(
    "aria-label",
    svg.closest("figure").querySelector("figcaption").textContent,
  );
}
for (const table of main.querySelectorAll("table")) {
  const scroller = document.createElement("div");
  scroller.className = "table";
  table.replaceWith(scroller);
  scroller.append(table);
}
document.fonts.ready.then(() => {
  if (location.hash)
    document.getElementById(location.hash.slice(1))?.scrollIntoView();
  update();
});

let examples;
async function example(name) {
  examples ??= fetch(new URL("examples.json", edition)).then((response) => {
    if (!response.ok) throw Error("Could not load examples");
    return response.json();
  });
  try {
    const spec = (await examples)[name];
    if (!spec) throw Error("This example is missing. Rebuild and reload the manual.");
    return spec;
  } catch (error) {
    examples = null;
    throw error;
  }
}

// Load the editor and compiler only on explicit request.
const runtimeURL = new URL("runtime/editor.js", document.currentScript.src);
for (const box of main.querySelectorAll("[data-example]")) {
  const bar = box.querySelector(".listing > div");
  const button = document.createElement("button");
  button.className = "try";
  button.textContent = "Try it!";
  bar.append(button);
  const failure = document.createElement("p");
  failure.setAttribute("role", "alert");
  failure.hidden = true;
  box.append(failure);
  button.onclick = async () => {
    button.disabled = true;
    button.textContent = "Opening…";
    failure.hidden = true;
    try {
      const [editor, spec] = await Promise.all([
        import(runtimeURL.href),
        example(box.dataset.example),
      ]);
      await editor.openExample(box, spec);
    } catch (error) {
      console.error(error);
      button.textContent = "Retry editor";
      failure.textContent = location.protocol === "file:"
        ? "Try it! needs a web server. Run ./web/watch.sh and open the URL it prints."
        : "Could not open the editor. " + error.message;
      failure.hidden = false;
    } finally {
      button.disabled = false;
    }
  };
}
