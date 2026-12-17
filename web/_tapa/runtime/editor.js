import { readJSON } from './gzip.js'
import { Compiler } from './client.js'
import {
  basicSetup, EditorState, StateField, Text, Decoration, EditorView, keymap,
  indentWithTab, strToU8, zipSync,
} from './editor-deps.js'

const packages = new URL('runtime/', document.querySelector('.guide-link').href)
const compiler = new Compiler(packages)

// The listing already contains Typst's highlighting. Index its lines without
// indentation so that excerpts still match inside an example's hidden wrapper.
function publishedLines(code) {
  const lines = new Map()
  if (!code) return lines
  const walker = document.createTreeWalker(code, NodeFilter.SHOW_TEXT)
  let text = '', spans = []
  function flush() {
    const key = text.trimStart()
    const indent = text.length - key.length
    if (key) lines.set(key, spans.map(([from, to, mark]) => [from - indent, to - indent, mark]))
    text = ''
    spans = []
  }
  while (walker.nextNode()) {
    const node = walker.currentNode
    const span = node.parentElement.closest('code span')
    const mark = span && Decoration.mark({ class: span.className, attributes: { style: span.style.cssText } })
    for (const [i, part] of node.data.split('\n').entries()) {
      if (i) flush()
      if (part && mark) spans.push([text.length, text.length + part.length, mark])
      text += part
    }
  }
  flush()
  return lines
}

// Edited lines and hidden setup have no published markup. Give them the
// same token classes without waiting for a successful compilation.
function tokens(rules) {
  return new RegExp(Object.entries(rules)
    .map(([name, rule]) => '(?<' + name + '>' + rule.source + ')')
    .join('|'), 'gu')
}

const typst = tokens({
  comment: /\/\/.*|\/\*.*?(?:\*\/|$)/,
  string: /"(?:\\.|[^"\\])*"?/,
  keyword: /(?:#|\b)(?:let|import|include|show|set|as|if|else|for|in|return|while|and|or|not|break|continue|context|true|false|none|auto)\b|=>|[=*+<>!]/,
  function: /(?<![\p{L}\p{N}_-])#?[\p{L}_][\p{L}\p{N}_-]*(?=[(\[])/u,
  variable: /[#@][\p{L}\p{N}_-]+/u,
  number: /\b\d+(?:\.\d+)?(?:pt|em|cm|mm|in|fr|deg|%)?/,
  symbol: /\.\.\./,
})
const bibtex = tokens({
  comment: /%.*/,
  keyword: /@[\w-]+/,
  function: /(?<=\{)[^,{}]+(?=,)/,
  string: /(?<![\w-])[\w-]+(?=\s*=)|\{[^{}]*\}|"(?:\\.|[^"\\])*"/,
  number: /\d+/,
})

function syntax(tab, published) {
  const pattern = tab.endsWith('.typ') ? typst : /\.bib(tex)?$/i.test(tab) ? bibtex : null
  return EditorView.decorations.compute(['doc'], ({ doc }) => {
    const marks = []
    for (let i = 1; i <= doc.lines; i++) {
      const line = doc.line(i)
      const key = line.text.trimStart()
      const original = published?.get(key)
      if (original) {
        const start = line.to - key.length
        for (const [from, to, mark] of original) {
          if (to > 0) marks.push(mark.range(start + Math.max(0, from), start + to))
        }
      } else if (pattern) {
        for (const match of line.text.matchAll(pattern)) {
          const token = Object.keys(match.groups).find(name => match.groups[name])
          const start = line.from + match.index
          marks.push(Decoration.mark({ class: 'syntax-' + token }).range(start, start + match[0].length))
        }
      }
    }
    return Decoration.set(marks)
  })
}

// Track the passage through insertions and deletions without marking the source itself.
const exampleLine = Decoration.line({ class: 'example-line' })
const focusRanges = StateField.define({
  create: () => [],
  update(ranges, tr) {
    if (!tr.docChanged) return ranges
    return ranges.map(({ from, to }) => ({
      from: tr.changes.mapPos(from, 1),
      to: tr.changes.mapPos(to, -1),
    })).filter(({ from, to }) => from < to)
  },
  provide: (field) =>
    EditorView.decorations.compute([field, 'doc'], (state) => {
      const lines = new Set()
      for (const { from, to } of state.field(field)) {
        const last = state.doc.lineAt(to).number
        for (let n = state.doc.lineAt(from).number; n <= last; n++) lines.add(n)
      }
      return Decoration.set(Array.from(lines, n => exampleLine.range(state.doc.line(n).from)))
    }),
})
const sessions = new Map()
let current

function download(name, bytes) {
  const link = document.createElement('a')
  link.download = name
  link.href = URL.createObjectURL(new Blob([bytes], { type: 'application/zip' }))
  link.click()
  setTimeout(() => URL.revokeObjectURL(link.href), 30000)
}

export async function openExample(box, spec) {
  // Closing an earlier example can change the height above this one.
  const top = box.getBoundingClientRect().top
  current?.close()
  const shift = box.getBoundingClientRect().top - top
  if (shift) window.scrollBy({top: shift, behavior: 'instant'})
  const name = box.dataset.example
  const files = { 'main.typ': spec.main, ...spec.files }
  const initialTab = spec.display || 'main.typ'
  const published = publishedLines(box.querySelector('.listing pre code'))
  const doc = Text.of(files[initialTab].split('\n'))
  const ranges = spec.display ? [[1, doc.lines]] : spec.focus
  const original = {
    files,
    ranges: ranges.map(([first, last]) => ({ from: doc.line(first).from, to: doc.line(last).to })),
  }
  const fresh = () => ({ files: { ...original.files }, ranges: original.ranges })
  let state = sessions.get(name) || fresh()
  let active = initialTab
  let revision = 0,
    timer,
    view,
    closed = false
  const host = document.createElement('div')
  host.className = 'playground'
  host.innerHTML = [
    '<div class="tools"><strong>Live example</strong><button data-action="reset">Reset</button>',
    '<button data-action="expand">Expand</button><button data-action="done">Done</button></div>',
    '<div class="workspace"><div class="editing"><div class="tabs">',
    '</div><div class="mount"></div>',
    '<div class="file-actions"><button data-action="copy">Copy</button>',
    '<button data-action="download">Download example ↓</button></div></div>',
    '<div class="output"><div class="report"><b>Output</b><span role="status">Loading Typst…</span>',
    '<button data-action="stop">Stop</button></div><div role="alert" hidden></div>',
    '<div class="render"></div></div></div>',
  ].join('')
  const find = (sel) => host.querySelector(sel)
  const action = (key) => find('[data-action=' + key + ']')
  const status = find('[role=status]'),
    alert = find('[role=alert]')
  const dialog = document.createElement('dialog')
  dialog.className = 'example-dialog'
  document.body.append(dialog)
  box.classList.add('editing-example')
  box.append(host)
  // Keep the published SVG in the document (including its shared glyphs).
  // It remains the authoritative output until any project file changes.
  const figure = box.querySelector(':scope > figure')
  const render = find('.render')
  if (figure) render.append(figure)
  const pristine = () => Object.keys(files).every(path => state.files[path] === files[path])
  const tabs = Object.keys(files).map(path => {
    const tab = document.createElement('button')
    tab.dataset.tab = path
    tab.textContent = path
    find('.tabs').append(tab)
    return tab
  })
  function updateTabs() {
    for (const tab of tabs) tab.setAttribute('aria-pressed', String(tab.dataset.tab === active))
    action('copy').textContent = 'Copy file'
  }
  const states = new Map()
  function edit(tab) {
    if (view) states.set(active, view.state)
    view?.destroy()
    active = tab
    updateTabs()
    const previous = states.get(tab)
    const source = state.files[tab]
    const next =
      previous && previous.doc.toString() === source
        ? previous
        : EditorState.create({
            doc: source,
            extensions: [
              basicSetup,
              syntax(tab, tab === initialTab ? published : null),
              tab === initialTab ? focusRanges.init(() => state.ranges) : [],
              EditorView.lineWrapping,
              keymap.of([indentWithTab]),
              EditorView.contentAttributes.of({
                'aria-label': tab + ' editor',
              }),
              EditorView.updateListener.of((change) => {
                if (!change.docChanged) return
                state.files[tab] = change.state.doc.toString()
                if (tab === initialTab) state.ranges = change.state.field(focusRanges)
                schedule(280)
              }),
            ],
          })
    view = new EditorView({ state: next, parent: find('.mount') })
  }
  for (const tab of tabs) tab.onclick = () => edit(tab.dataset.tab)
  function fail(message) {
    alert.hidden = false
    alert.textContent = message
    status.textContent = host.dataset.render ? 'Previous output' : 'No output yet'
    action('stop').hidden = true
  }
  function schedule(delay = 0) {
    clearTimeout(timer)
    const job = ++revision
    alert.hidden = true
    if (figure && pristine()) {
      compiler.cancelPending()
      render.querySelector('img')?.remove()
      figure.hidden = false
      host.dataset.render = job
      status.textContent = 'Original output'
      action('stop').hidden = true
      return
    }
    action('stop').hidden = false
    status.textContent = delay ? 'Updating…' : 'Compiling…'
    timer = setTimeout(async () => {
      const width = pageWidth()
      const project = Object.fromEntries(Object.entries(state.files).map(([path, text]) => ['/' + path, text]))
      project['/__tapa_render.typ'] =
        '#set page(width: ' + width + 'pt, height: auto, margin: 4pt)\n#set text(size: 12pt)\n#include "main.typ"'
      const result = await compiler.compile('/__tapa_render.typ', project, status)
      if (closed || job !== revision || result.cancelled) return
      if (result.error) {
        const d = result.diagnostics?.find((d) => d.severity === 'error') || result.diagnostics?.[0]
        if (!d) return fail(result.error)
        const line = Number(d.range?.split(':')[0]) + 1
        const file = d.path?.replace(/^\//, '') || 'main.typ'
        return fail(file + (line ? ' · line ' + line : '') + ' — ' + d.message)
      }
      const img = new Image()
      img.alt = 'Compiled example'
      const url = URL.createObjectURL(new Blob([result.svg], { type: 'image/svg+xml' }))
      img.src = url
      try {
        await img.decode()
        if (closed || job !== revision) return
        if (figure) figure.hidden = true
        render.querySelector('img')?.remove()
        render.append(img)
        status.textContent = Math.round(result.ms) + ' ms · Typst'
        action('stop').hidden = true
        host.dataset.render = job
      } catch {
        if (job === revision) fail('Could not display the result.')
      } finally {
        URL.revokeObjectURL(url)
      }
    }, delay)
  }
  // Follow the same responsive layout as the static example. The SVG
  // viewBox uses Typst points, even when CSS scales it to fit the column.
  function pageWidth() {
    const narrow = getComputedStyle(render).getPropertyValue('--preview-width').trim() === 'narrow'
    const svg = figure?.querySelector(narrow ? '.preview-narrow svg' : '.preview-wide svg')
    return svg?.viewBox.baseVal.width || (narrow ? 240 : 440)
  }
  let lastWidth = pageWidth()
  function updateWidth() {
    const next = pageWidth()
    if (lastWidth === next) return
    lastWidth = next
    schedule()
  }
  window.addEventListener('resize', updateWidth)
  action('stop').onclick = () => {
    ++revision
    clearTimeout(timer)
    compiler.stop()
    fail('Stopped. Edit or reset to compile again.')
  }
  action('reset').onclick = () => {
    state = fresh()
    view.destroy()
    view = null
    states.clear()
    edit(initialTab)
    schedule()
  }
  action('copy').onclick = async () => {
    try {
      await navigator.clipboard.writeText(state.files[active])
      action('copy').textContent = 'Copied ✓'
      setTimeout(updateTabs, 1400)
    } catch {
      view.focus()
      view.dispatch({ selection: { anchor: 0, head: view.state.doc.length } })
    }
  }
  action('download').onclick = async () => {
    const button = action('download')
    button.disabled = true
    try {
      const archive = Object.create(null)
      const { files: sources, licenses } = await readJSON(new URL('sources.json.gz', packages))
      for (const [path, source] of Object.entries(sources)) {
        if (source !== null) {
          archive[path.slice(1)] = strToU8(source)
        } else {
          const response = await fetch(new URL('assets' + path, packages))
          if (!response.ok) throw Error(path)
          archive[path.slice(1)] = new Uint8Array(await response.arrayBuffer())
        }
      }
      archive['LICENSES.txt'] = strToU8(Object.entries(licenses).map(([key, text]) => key + '\n' + text).join('\n\n'))
      for (const [path, text] of Object.entries(state.files)) archive[path] = strToU8(text)
      download('example-' + name + '.zip', zipSync(archive))
    } catch (error) {
      fail('Could not package the example. Check your connection and retry.')
    } finally {
      button.disabled = false
    }
  }
  function expand() {
    if (dialog.open) {
      dialog.close()
      box.append(host)
    } else {
      dialog.append(host)
      dialog.showModal()
    }
    action('expand').textContent = dialog.open ? 'Collapse' : 'Expand'
    view.requestMeasure()
    updateWidth()
  }
  dialog.oncancel = (e) => {
    e.preventDefault()
    expand()
  }
  action('expand').onclick = expand
  function close() {
    closed = true
    window.removeEventListener('resize', updateWidth)
    clearTimeout(timer)
    compiler.cancelPending()
    if (figure) {
      figure.hidden = false
      box.append(figure)
    }
    sessions.set(name, state)
    view.destroy()
    dialog.close()
    host.remove()
    dialog.remove()
    box.classList.remove('editing-example')
    box.querySelector('.try').textContent = 'Try it!'
    current = null
  }
  current = { close }
  action('done').onclick = () => {
    close()
    box.querySelector('.try').focus({ preventScroll: true })
  }
  edit(active)
  schedule()
}
