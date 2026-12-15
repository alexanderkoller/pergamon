import { readJSON } from '../runtime/gzip.js'
import { basicSetup } from 'codemirror'
import { EditorState, StateField, Text } from '@codemirror/state'
import { Decoration, EditorView, keymap } from '@codemirror/view'
import { StreamLanguage } from '@codemirror/language'
import { indentWithTab } from '@codemirror/commands'
import { strToU8, zipSync } from 'fflate'
import { Compiler } from '../runtime/client.js'

const edition = new URL(document.querySelector('.guide-link').href)
const packages = new URL('packages/', edition)
const compiler = new Compiler(packages)
const grammar = StreamLanguage.define({
  token(stream) {
    if (stream.eatSpace()) return null
    if (stream.match(/\/\/.*|%.*/)) return 'comment'
    if (stream.match(/"(?:\\.|[^"\\])*"/)) return 'string'
    if (stream.match(/#?(let|import|show|set|as|if|else|for|in|return|true|false|none|auto)\b/))
      return 'keyword'
    if (stream.match(/(?:#|@)[\w-]+|[\w-]+(?=\()/)) return 'function'
    if (stream.match(/[\w-]+(?=\s*[:=])/)) return 'propertyName'
    if (stream.match(/\d+(?:\.\d+)?(?:pt|em|%)?/)) return 'number'
    stream.match(/[\w-]+/) || stream.next()
    return null
  },
})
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
  const initialTab = spec.showBib ? 'bib' : 'main'
  const doc = Text.of(spec[initialTab].split('\n'))
  // Frozen editions used a single pair of line numbers.
  const ranges = spec.showBib ? [[1, doc.lines]] :
    Array.isArray(spec.focus[0]) ? spec.focus : [spec.focus]
  const original = {
    main: spec.main,
    bib: spec.bib,
    ranges: ranges.map(([first, last]) => ({ from: doc.line(first).from, to: doc.line(last).to })),
  }
  let state = sessions.get(name) || { ...original }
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
    '<button data-tab="main">main.typ</button>',
    '<button data-tab="bib">bibliography.bib</button></div><div class="mount"></div>',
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
  const tabs = [...host.querySelectorAll('[data-tab]')]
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
    const source = state[tab]
    const next =
      previous && previous.doc.toString() === source
        ? previous
        : EditorState.create({
            doc: source,
            extensions: [
              basicSetup,
              grammar,
              tab === initialTab ? focusRanges.init(() => state.ranges) : [],
              EditorView.lineWrapping,
              keymap.of([indentWithTab]),
              EditorView.contentAttributes.of({
                'aria-label': tab === 'bib' ? 'BibTeX editor' : 'Typst editor',
              }),
              EditorView.updateListener.of((change) => {
                if (!change.docChanged) return
                state[tab] = change.state.doc.toString()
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
    action('stop').hidden = false
    status.textContent = delay ? 'Updating…' : 'Compiling…'
    alert.hidden = true
    timer = setTimeout(async () => {
      // Keep user line numbers intact. The browser maps this edition's import to its bundled library.
      const source = state.main.replaceAll('#import "' + spec.package + '"', '#import "/lib.typ"')
      const width = find('.output').clientWidth < 440 ? 260 : 440
      const result = await compiler.compile('/render.typ', {
        '/render.typ':
          '#set page(width: ' +
          width +
          'pt, height: auto, margin: 4pt)\n#set text(size: 12pt)\n#include "main.typ"',
        '/main.typ': source,
        '/bibliography.bib': state.bib,
      }, status)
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
        find('.render').replaceChildren(img)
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
  action('stop').onclick = () => {
    ++revision
    clearTimeout(timer)
    compiler.stop()
    fail('Stopped. Edit or reset to compile again.')
  }
  action('reset').onclick = () => {
    state = { ...original }
    view.destroy()
    view = null
    states.clear()
    edit(initialTab)
    schedule()
  }
  action('copy').onclick = async () => {
    try {
      await navigator.clipboard.writeText(state[active])
      action('copy').textContent = 'Copied ✓'
      setTimeout(updateTabs, 1400)
    } catch {
      view.focus()
      view.dispatch({ selection: { anchor: 0, head: view.state.doc.length } })
    }
  }
  action('download').onclick = async () => {
    const files = { 'main.typ': strToU8(state.main), 'bibliography.bib': strToU8(state.bib) }
    const button = action('download')
    button.disabled = true
    try {
      // The unreleased library is not available on Universe. Ship the same
      // virtual project tree that the compiler sees, including the plugin.
      if (spec.package === 'lib.typ') {
        const get = async (path) => {
          const response = await fetch(path)
          if (!response.ok) throw Error(path)
          return response
        }
        const { files: sources } = await readJSON(new URL('sources.json.gz', packages))
        for (const [path, source] of Object.entries(sources)) {
          if (!/^\/(lib\.typ$|src\/|packages\/)/.test(path)) continue
          files[path.slice(1)] =
            source === null
              ? new Uint8Array(await (await get(new URL('.' + path, import.meta.url))).arrayBuffer())
              : strToU8(source)
        }
        files['LICENSES.txt'] = strToU8(await (await get(new URL('builder/licenses.txt', edition))).text())
      }
      download('pergamon-' + name + '.zip', zipSync(files))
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
    schedule()
  }
  dialog.oncancel = (e) => {
    e.preventDefault()
    expand()
  }
  action('expand').onclick = expand
  function close() {
    closed = true
    clearTimeout(timer)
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
