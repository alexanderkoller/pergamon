import { groups, encode, generate } from './controls.js'

const $ = (selector) => document.querySelector(selector)
const make = (tag, text = '') => Object.assign(document.createElement(tag), { textContent: text })
const schema = await fetch('schema.json').then((r) => r.json())
const pkg = schema.dev ? '/lib.typ' : '@preview/pergamon:' + schema.version
// Tapa adjusts this link for the root copy and each versioned edition.
const client = $('#compiler').href
const { Compiler } = await import(client)
const compiler = new Compiler(new URL('../runtime/', location.href))
$('#licenses').href = new URL('editor-licenses.txt', client)
const family = $('#family'),
  status = $('output'),
  preview = $('#preview')
const changes = new Map()
let controls,
  timer,
  id = 0,
  bib = ''
const edition = $('#edition')
const catalog = new URL('../versions.json', client)
const { versions } = await fetch(catalog).then(r => r.json())
for (const name of versions) {
  const url = new URL('../' + name + '/builder/', catalog)
  edition.add(new Option(name === 'dev' ? 'Development' : 'v' + name, url.href, false, name === schema.version))
}
edition.onchange = () => {
  if (edition.value) location.href = edition.value + location.hash
}
$('#instructions').textContent = schema.dev
  ? 'Save my-style.typ in the root of your Pergamon development checkout. Compile with that directory as the Typst project root.'
  : 'Save my-style.typ alongside your main Typst file. Replace references.bib with your bibliography file.'
$('#usage').textContent =
  '#import "' +
  pkg +
  '": *\n#import "my-style.typ": my-style\n\n#add-bib-resource(read("references.bib"))\n#show: refsection.with(style: my-style)\n\n#cite("your-key")\n#print-bibliography()'

function panel(name) {
  for (const button of document.querySelectorAll('[data-panel]')) {
    const active = name === button.dataset.panel
    button.setAttribute('aria-pressed', active)
    $('#' + button.dataset.panel).hidden = !active
  }
  const view = $('section')
  view.scrollTop = 0
  // On phones the code and BibTeX panels expand into the page, above the settings.
  if (getComputedStyle(view).position === 'static') view.scrollIntoView({ block: 'start' })
}
for (const button of document.querySelectorAll('[data-panel]'))
  button.onclick = () => panel(button.dataset.panel)
$('#how').onclick = () => panel('code')

function setting(c) {
  const box = make('div'),
    row = make('div')
  row.className = 'setting'
  box.dataset.search = (c.label + ' ' + c.key).toLowerCase()
  const label = make('label', c.label)
  const input = make(c.options ? 'select' : 'input')
  input.name = input.id = label.htmlFor = c.id
  if (c.options) for (const name of c.options.keys()) input.add(new Option(name, name))
  else input.type = ['number', 'checkbox'].includes(c.kind) ? c.kind : 'text'
  if (c.kind === 'number') {
    input.min = 1
    input.max = 9999
    input.placeholder = 'Auto'
  }
  if (c.kind === 'fields') input.placeholder = 'pages, url'
  if (c.kind === 'terms') input.placeholder = 'Default'
  if (c.kind === 'text') {
    input.title = 'Spaces appear as · when the field is not focused.'
    input.onfocus = () => {
      input.value = changes.get(c.id) ?? c.initial
    }
    input.onblur = () => sync(c)
  }
  const help = make('button', '?'),
    reset = make('button', '↺')
  reset.className = 'reset-setting'
  help.setAttribute('aria-expanded', 'false')
  help.setAttribute('aria-label', 'Help for ' + c.label)
  reset.setAttribute('aria-label', 'Reset ' + c.label)
  const note = make('div')
  note.className = 'help'
  note.hidden = true
  note.id = c.id + '-help'
  help.setAttribute('aria-controls', note.id)
  const doc = c.doc
    .split(/\n\s*\n/)[0]
    .replace(/\s+/g, ' ')
    .replaceAll('#biblatex', 'BibLaTeX')
    .replaceAll('#bibtypst', 'Pergamon')
  note.textContent = doc + '\n\n' + c.key + (c.raw.length < 72 ? ' = ' + c.raw : '') + '\n'
  const link = make('a', 'API reference ↗')
  link.href = '../api/' + c.fn + '/#' + c.key
  link.target = '_blank'
  note.append(link)
  help.onclick = () => {
    note.hidden = !note.hidden
    help.setAttribute('aria-expanded', !note.hidden)
  }
  row.append(label, help, reset, input)
  box.append(row, note)
  Object.assign(c, { box, input, row })
  reset.onclick = () => {
    changes.delete(c.id)
    sync(c)
    update()
  }
  input.oninput = () => {
    const value = input.type === 'checkbox' ? String(input.checked) : input.value
    if (value === c.initial || (value === '' && c.kind === 'number')) changes.delete(c.id)
    else if (encode(c, value) === undefined) {
      input.setCustomValidity(
        c.kind === 'fields'
          ? 'Enter comma-separated field names.'
          : 'Enter a valid value between 1 and 9999 or a short text value.',
      )
      input.reportValidity()
      return
    } else changes.set(c.id, value)
    input.setCustomValidity('')
    // Default reference minnames is unlimited. Lower it along with the threshold.
    if (['maxnames', 'maxalphanames'].includes(c.key)) {
      const min = controls.find(
        (other) => other.scope === c.scope && other.key === c.key.replace('max', 'min'),
      )
      if (min && Number(changes.get(min.id) ?? min.initial) > Number(value) && value) {
        if (min.initial === '1') changes.delete(min.id)
        else changes.set(min.id, '1')
        sync(min)
      }
    }
    update(input.type === 'text' || input.type === 'number' ? 120 : 0)
  }
  sync(c)
  return box
}

function sync(c) {
  const value = changes.get(c.id) ?? c.initial
  if (c.kind === 'checkbox') c.input.checked = value === 'true'
  else
    c.input.value =
      c.kind === 'text' && c.input !== document.activeElement ? value.replaceAll(' ', '·') : value
  c.input.setCustomValidity('')
}

// A collapse near the end can shorten the scroll range and move the summary
// under the pointer. Keep just the visible space until the reader scrolls back.
const sidebars = document.querySelectorAll('[data-scope]')
for (const sidebar of sidebars) {
  const settings = sidebar.querySelector('.groups')
  function visibleHeight() {
    const bottom = getComputedStyle(sidebar).overflowY === 'visible'
      ? innerHeight
      : sidebar.getBoundingClientRect().bottom
    return Math.max(0, bottom - settings.getBoundingClientRect().top)
  }
  settings.addEventListener('click', (event) => {
    if (event.target.closest('details[open] > summary, button[aria-expanded="true"]'))
      settings.style.minHeight = visibleHeight() + 'px'
  }, true)
  function releaseSpace() {
    if (!settings.style.minHeight) return
    const height = visibleHeight()
    if (height < parseFloat(settings.style.minHeight)) settings.style.minHeight = height + 'px'
  }
  sidebar.addEventListener('scroll', releaseSpace)
  window.addEventListener('scroll', releaseSpace)
  window.addEventListener('resize', () => { settings.style.minHeight = '' })
}

const switches = document.querySelectorAll('[data-target]')
function selectScope(scope) {
  $('.layout').dataset.active = scope
  for (const button of switches)
    button.setAttribute('aria-pressed', button.dataset.target === scope)
}
for (const button of switches) {
  button.onclick = () => {
    selectScope(button.dataset.target)
    // Phone settings scroll with the page, below the pinned preview and switch.
    const sidebar = $('#' + button.dataset.target)
    if (getComputedStyle(sidebar).overflowY === 'visible')
      sidebar.scrollIntoView({ block: 'nearest' })
  }
}

function resetScroll() {
  for (const sidebar of sidebars) {
    sidebar.scrollTop = 0
    sidebar.querySelector('.groups').style.minHeight = ''
  }
}

function render(params) {
  changes.clear()
  family.value = params.get('style')
  if (!family.value) family.value = 'authoryear'
  const sections = groups(schema, family.value)
  controls = sections.flatMap((s) => s.controls)
  for (const sidebar of sidebars) sidebar.querySelector('.groups').replaceChildren()
  for (const section of sections) {
    const { scope } = section
    const group = $('#' + scope + ' .groups')
    const details = make('details'),
      title = make('summary', section.title)
    title.append(make('span'))
    details.append(title)
    details.open = !group.querySelector('details')
    for (const c of section.controls) {
      const value = params.get(c.id)
      if (value !== null && value !== c.initial && encode(c, value) !== undefined)
        changes.set(c.id, value)
      const box = setting(c)
      box.dataset.search += ' ' + scope + ' style ' + section.title.toLowerCase()
      details.append(box)
    }
    group.append(details)
  }
  $('#search').value = ''
  filterSettings('')
  update()
}

$('#search').oninput = (event) => filterSettings(event.target.value.trim().toLowerCase())
function filterSettings(q) {
  resetScroll()
  for (const section of document.querySelectorAll('details')) {
    const boxes = [...section.querySelectorAll('[data-search]')]
    if (q && !section.dataset.before) section.dataset.before = String(section.open)
    for (const box of boxes) box.hidden = !box.dataset.search.includes(q)
    section.hidden = boxes.every((box) => box.hidden)
    if (q) section.open = !section.hidden
    else if (section.dataset.before) {
      section.open = section.dataset.before === 'true'
      delete section.dataset.before
    }
  }
  for (const sidebar of sidebars)
    sidebar.querySelector('p').hidden = !!sidebar.querySelector('details:not([hidden])')
  const active = $('#' + $('.layout').dataset.active)
  const firstMatch = $('details:not([hidden])')
  if (firstMatch && !active.querySelector('details:not([hidden])'))
    selectScope(firstMatch.closest('aside').dataset.scope)
}
family.onchange = () =>
  render(
    new URLSearchParams([
      ['style', family.value],
      ...[...changes].filter(([key]) => key.startsWith('reference.')),
    ]),
  )
$('#reset').onclick = () => render(new URLSearchParams([['style', family.value]]))
window.onhashchange = () => render(new URLSearchParams(location.hash.slice(1)))

function update(delay = 0) {
  for (const c of controls) {
    c.row.classList.toggle('changed', changes.has(c.id))
  }
  for (const section of document.querySelectorAll('details')) {
    section.querySelector('summary span').textContent =
      section.querySelectorAll('.changed').length || ''
  }
  const params = new URLSearchParams([['style', family.value], ...changes])
  history.replaceState(null, '', '#' + params)
  const source = generate(family.value, controls, changes, pkg)
  $('#source').textContent = source
  $('#download').href = 'data:text/plain;charset=utf-8,' + encodeURIComponent(source)
  $('#summary').textContent =
    (bib ? 'Your BibTeX' : 'Sample bibliography') +
    ' · ' +
    (changes.size ? changes.size + ' changed' : 'Defaults')
  if (id) status.textContent = 'Typesetting…'
  $('#error').hidden = true
  const revision = ++id
  clearTimeout(timer)
  timer = setTimeout(() => {
    // The virtual file system mounts this exact edition at /lib.typ.
    compiler
      .compile('/preview.typ', {
        '/preview.typ': schema.preview,
        '/sample.bib': schema.sample,
        '/my-style.typ': generate(family.value, controls, changes, '/lib.typ', !!bib),
        '/custom.bib': bib,
      }, status)
      .then((data) => {
        if (!data.cancelled && revision === id) showPreview({ ...data, id: revision })
      })
  }, delay)
}

function fail(message) {
  status.textContent = 'Preview unavailable'
  preview.hidden = true
  $('#error').hidden = false
  $('#error').textContent = message
}
async function showPreview(data) {
  if (data.id !== id) return
  if (data.error)
    return fail((bib ? 'Check your BibTeX or switch to the sample. ' : '') + data.error.slice(0, 320))
  const url = URL.createObjectURL(new Blob([data.svg], { type: 'image/svg+xml' }))
  preview.src = url
  try {
    await preview.decode()
    if (data.id !== id) return
    preview.hidden = false
    status.textContent = Math.round(data.ms) + ' ms · Typst'
    status.dataset.memory = data.bytes
    status.dataset.id = id
  } catch {
    if (data.id === id) fail('Unable to display SVG')
  } finally {
    URL.revokeObjectURL(url)
  }
}

$('#file').onchange = async (event) => {
  const file = event.target.files[0]
  if (!file) return
  if (file.size > 100000) return fail('Choose a BibTeX file under 100 KB.')
  $('#bib').value = await file.text()
}
$('#sample').onclick = () => {
  bib = $('#bib').value = $('#file').value = ''
  panel('paper')
  update()
}
$('#apply').onclick = () => {
  bib = $('#bib').value.trim()
  panel('paper')
  update()
}
async function copy(button, text) {
  try {
    await navigator.clipboard.writeText(text)
    const caption = button.querySelector('span') || button
    const label = caption.textContent
    button.disabled = true
    caption.textContent = 'Copied ✓'
    setTimeout(() => {
      caption.textContent = label
      button.disabled = false
    }, 1400)
  } catch {
    $('dialog h2').textContent = button.id === 'share' ? 'Share this style' : 'Copy style code'
    $('dialog textarea').value = text
    $('dialog').showModal()
    $('dialog textarea').select()
  }
}
$('dialog button').onclick = () => $('dialog').close()
$('#share').onclick = () => copy($('#share'), location.href)
$('#copy').onclick = () => copy($('#copy'), $('#source').textContent)
window.onhashchange()
