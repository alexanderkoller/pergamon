const main = document.querySelector("main");
const edition = new URL(".", document.querySelector(".guide-link").href);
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
const runtimeURL = new URL("./editor.js", import.meta.url);
for (const box of main.querySelectorAll("[data-example]")) {
  const bar = box.querySelector(".listing > div");
  if (!bar) continue;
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
        ? "Try it! needs a web server. Open the preview URL from tapa watch."
        : "Could not open the editor. " + error.message;
      failure.hidden = false;
    } finally {
      button.disabled = false;
    }
  };
}
