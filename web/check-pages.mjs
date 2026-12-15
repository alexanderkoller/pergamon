// Check the static site without a browser, including all version switches.
import assert from 'node:assert/strict'
import { readFileSync, readdirSync, existsSync } from 'node:fs'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { parseHTML } from 'linkedom'

const dist = fileURLToPath(new URL('./dist/', import.meta.url))
const pages = new Map()
const examples = JSON.parse(readFileSync(join(dist, 'dev/examples.json'), 'utf8'))
const seen = new Set()
function checkExamples(document, file) {
  for (const box of document.querySelectorAll('main [data-example]')) {
    const index = Number(box.dataset.example)
    const spec = examples[index]
    assert(spec && !seen.has(index), file + ' missing or duplicate example ' + index)
    seen.add(index)
    assert.doesNotMatch(spec.main, /^\s*\/\/ (begin|end)\s*$/m, file)
    const lines = spec.main.split('\n')
    const expected = spec.showBib ? spec.bib : spec.focus.map(([first, last]) => {
      assert(first >= 1 && first <= last && last <= lines.length, file)
      const region = lines.slice(first - 1, last)
      const indent = Math.min(...region.filter(l => l.trim()).map(l => l.match(/^ */)[0].length))
      return region.map(l => l.slice(indent)).join('\n')
    }).join('\n\n')
    assert.equal(box.querySelector('pre code').textContent, expected, file)
  }
}
const base = new URL('https://example.org/pergamon/')
for (const file of readdirSync(dist, { recursive: true })) {
  if (!file.endsWith('index.html') || file.endsWith('builder/index.html')) continue
  const { document } = parseHTML(readFileSync(join(dist, file), 'utf8'))
  if (file.startsWith('dev/')) checkExamples(document, file)
  const url = new URL(file.replace(/index.html$/, ''), base)
  const ids = [...document.querySelectorAll('[id]')].map(node => node.id)
  assert.equal(new Set(ids).size, ids.length, file + ' duplicate ID')
  assert.equal(document.querySelectorAll('h1').length, 1, file)
  if (document.body.classList.contains('api')) {
    assert(document.querySelector('aside a'), file)
    assert(!document.querySelector('main.api-entries'), file)
    if (document.querySelector('section.function')) {
      assert(document.querySelector('#chapters a[aria-current="page"]'), file)
      assert(document.querySelector('.api-heading h1'), file)
      assert(!document.querySelector('main details .signature, main details .param-default, main details.param-default'), file)
    }
    assert.equal(document.querySelectorAll('.signature a').length,
      document.querySelectorAll('.parameter').length, file)
  } else {
    assert(!document.querySelector('.function, .variable, #api-chapter'), file)
  }
  pages.set(url.href, { document, ids: new Set(ids) })
}
assert(pages.has(new URL('dev/api/print-bibliography/', base).href))
assert.equal(seen.size, examples.length, 'Lost examples when splitting the manual')
for (const [url, { document }] of pages) {
  for (const a of document.querySelectorAll('[href], [src]')) {
    const target = new URL(a.getAttribute('href') ?? a.getAttribute('src'), url)
    if (target.origin !== base.origin) continue
    const id = target.hash.slice(1)
    target.hash = ''
    const message = url + ' → ' + target + '#' + id
    assert(target.href.startsWith(base.href), message)
    const file = target.href.slice(base.href.length)
    assert(existsSync(join(dist, file, file.endsWith('/') || !file ? 'index.html' : '')), message)
    if (id) assert(pages.get(target.href)?.ids.has(id), message)
  }
}
console.log('Checked', pages.size, 'guide and API pages.')
