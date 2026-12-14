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
const entries = [];
let chapter, group;
for (const h of main.querySelectorAll("h2, h3, h4, main > h5")) {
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
  const current =
    entries.findLast((e) => e.h.getBoundingClientRect().top <= 114) ||
    entries[0];
  // Keep the hero visible when switching at the top of the manual.
  const hash = scrollY < 10 ? "" : current.h.id;
  for (const link of versions.querySelectorAll("a")) {
    if (link.hash.slice(1) !== hash) link.hash = hash;
  }
  if (current === active) return;
  active?.a.removeAttribute("aria-current");
  current.a.setAttribute("aria-current", "location");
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
function filter() {
  const q = search.value.toLowerCase().trim();
  for (const { a } of entries)
    a.hidden = !a.textContent.toLowerCase().includes(q);
  chapters.classList.toggle("filtered", !!q);
  chapters.parentElement.scrollTop = 0;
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
    chapters.parentElement.scrollTop = 0;
    search.focus();
  }
  if (e.key === "Enter" && e.target === search) {
    entries.find(({ a }) => !a.hidden)?.a.click();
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

// The CSS defines defaults for both screen sizes. Keep manual overrides
// when resizing, and let untouched controls follow the media queries.
const panel = document.createElement("details");
panel.id = "adjust";
panel.innerHTML = `
  <summary>Reading settings</summary>
  <label>Typeface
    <select data-key="face">
      <option value="Libertinus">Libertinus Serif</option>
      <option value="system-ui">System sans</option>
      <option>Georgia</option>
    </select>
  </label>
  <label>Size <output></output>
    <input data-key="size" type="range" min="15" max="24">
  </label>
  <label>Line height <output></output>
    <input data-key="leading" type="range" min="1.25" max="1.85" step=".05">
  </label>
  <label>Max width <output></output>
    <input data-key="measure" type="range" min="480" max="760" step="10">
  </label>
  <label>Sidebar gap <output></output>
    <input data-key="gutter" type="range" min="30" max="240" step="2">
  </label>
  <label>Alignment
    <select data-key="alignment"><option>left</option><option>justify</option></select>
  </label>
  <label>Paper
    <select data-key="paper">
      <option value="#fff">White</option>
      <option value="#fffefa">Original warm white</option>
      <option value="#fdfdfc">Neutral off-white</option>
    </select>
  </label>`;
const drawer = matchMedia("(max-width:820px)");
function placeSettings() {
  panel.open = false;
  if (drawer.matches) chapters.before(panel);
  else document.body.append(panel);
}
function syncSettings() {
  const style = getComputedStyle(document.body);
  for (const control of panel.querySelectorAll("[data-key]")) {
    const value = style.getPropertyValue("--" + control.dataset.key).trim();
    control.value = value.replace(/px$/, "");
    const output = control.parentElement.querySelector("output");
    if (output) output.value = value;
  }
}
panel.oninput = ({ target }) => {
  const key = target.dataset.key;
  const unit = ["size", "measure", "gutter"].includes(key) ? "px" : "";
  document.body.style.setProperty("--" + key, target.value + unit);
  syncSettings();
};
placeSettings();
syncSettings();
drawer.addEventListener("change", placeSettings);
matchMedia("(max-width:600px)").addEventListener("change", syncSettings);

// Load the editor and compiler only on explicit request.
const runtimeURL = new URL("runtime/editor.js", document.currentScript.src);
for (const box of main.querySelectorAll("[data-example]")) {
  const bar = box.querySelector(".listing > div");
  const button = document.createElement("button");
  button.className = "try";
  button.textContent = "Try it!";
  bar.append(button);
  button.onclick = async () => {
    button.disabled = true;
    button.textContent = "Opening…";
    try {
      const [editor, spec] = await Promise.all([
        import(runtimeURL.href),
        fetch("examples/" + box.dataset.example + ".json").then((r) =>
          r.json(),
        ),
      ]);
      await editor.openExample(box, spec);
    } catch (error) {
      console.error(error);
      button.textContent = "Retry editor";
    } finally {
      button.disabled = false;
    }
  };
}
