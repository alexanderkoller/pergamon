// Split the native Typst export at assembly time, including frozen editions.
import { existsSync, mkdirSync, readFileSync, readdirSync, unlinkSync, writeFileSync } from 'node:fs'
import { join, relative, resolve } from 'node:path'
import { parseHTML } from 'linkedom'

const dist = resolve(process.argv[2])
const slug = name => name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')
const title = heading => heading.textContent.replace(/^\d+(?:\.\d+)* /, '')
const commands = new Set(['citeg', 'citen', 'citename', 'citep', 'citet', 'citeyear'])
const index = 'api/'

function element(doc, tag, text, cls) {
  const node = doc.createElement(tag)
  if (text) node.textContent = text
  if (cls) node.className = cls
  return node
}

function link(doc, href, text, cls) {
  const node = element(doc, 'a', text, cls)
  node.setAttribute('href', href)
  return node
}

// Tidy already supplies the types, links and syntax-highlighted defaults.
// Move them beside the corresponding names without parsing Typst expressions.
function layout(section, name, anchor, secondary) {
  const doc = section.ownerDocument
  const head = element(doc, 'div', '', 'api-heading')
  const heading = element(doc, secondary ? 'h2' : 'h1', name)
  anchor(section.querySelector('h4'), heading, name)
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
  const result = signature.lastChild.textContent.trim()
  if (result.startsWith('→')) head.append(element(doc, 'span', result, 'returns'))
  const parameters = [...section.querySelectorAll('.parameter')]
  const list = element(doc, 'div', '', 'signature')
  for (const [i, arg] of parameters.entries()) {
    const old = arg.querySelector('h6')
    const key = old.textContent
    const type = old.nextElementSibling
    const label = element(doc, secondary ? 'h3' : 'h2', key)
    const id = (secondary ? name + '-' : '') + slug(key)
    anchor(old, label, id)
    const row = link(doc, '#' + id, key)
    const meta = element(doc, 'div', '', 'param-heading')
    meta.append(label)
    if (type?.matches('p') && type.firstElementChild?.matches('code:only-child') &&
        type.textContent === type.firstElementChild.textContent) {
      row.append(element(doc, 'span', ': ' + type.textContent))
      meta.append(element(doc, 'span', type.textContent, 'param-type'))
      type.remove()
    }
    if (i < parameters.length - 1) row.append(',')
    list.append(row)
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
  if (parameters.length) head.after(list)
  signature.parentElement.replaceWith(element(doc, 'div', 'Parameters', 'param-label'))
}

function split(folder, html) {
  const { document: doc } = parseHTML(html)
  const main = doc.querySelector('main')
  const overview = element(doc, 'main')
  const pages = new Map([['', main], [index, overview]])
  const chapterBody = main.querySelector('#api-chapter')
  if (chapterBody) {
    overview.append(...chapterBody.childNodes)
    chapterBody.remove()
  } else {
    // Frozen editions before the chapter marker (0.8.0).
    const first = main.querySelector('section.function')
    const children = [...main.children]
    const firstBlock = children.findIndex(node => node.contains(first))
    const start = children.slice(0, firstBlock).findLastIndex(el => el.matches('h2'))
    if (!first || start < 0) throw Error('Cannot locate the Tidy reference chapter')
    for (const el of children.slice(start)) {
      if (el !== children[start] && el.matches('h2')) break
      overview.append(el)
    }
  }
  const targets = new Map()
  const groups = []
  const aliases = new Map()
  function anchor(old, node, id) {
    if (old.id) targets.set(old.id, node)
    node.id = id
    old.replaceWith(node)
  }
  const chapter = overview.querySelector('h2')
  aliases.set(slug(title(chapter)), index)
  aliases.set('detailed-documentation', index)
  anchor(chapter, element(doc, 'h1', 'API reference'), 'api-reference')
  let group
  for (const el of overview.querySelectorAll('h3, section.function, section.variable')) {
    if (el.matches('h3')) {
      const name = title(el)
      const id = slug(name)
      const heading = element(doc, 'h2', el.textContent)
      anchor(el, heading, id)
      group = { name, id, items: [] }
      groups.push(group)
      aliases.set(id, index + '#' + id)
      continue
    }
    const name = el.querySelector('h4').textContent
    const secondary = commands.has(name)
    const path = index + (secondary ? 'cite' : slug(name)) + '/'
    if (!pages.has(path)) pages.set(path, element(doc, 'main'))
    const href = path + (secondary ? '#' + name : '')
    aliases.set(name, href)
    group.items.push({ name, href })
    const entry = link(doc, href.slice(index.length), name, 'api-entry')
    if (el.parentElement !== overview) el.parentElement.classList.add('api-entries')
    el.replaceWith(entry)
    pages.get(path).append(el)
    layout(el, name, anchor, secondary)
  }
  // Resolve the original loc-* references after every destination has moved.
  const routes = new Map()
  for (const [path, page] of pages) {
    for (const node of page.querySelectorAll('[id]')) routes.set(node, path)
  }
  const ids = new Map([...routes.keys()].map(node => [node.id, node]))
  for (const [path, page] of pages) {
    const up = '../'.repeat(path.split('/').length - 1)
    const local = new Map([...page.querySelectorAll('[id]')].map(node => [node.id, node]))
    for (const a of page.querySelectorAll('a[href^="#"]')) {
      const id = a.getAttribute('href').slice(1)
      const node = targets.get(id) || local.get(id) || ids.get(id)
      if (!node) continue
      const dest = routes.get(node)
      const prefix = dest === path ? '' : up + dest
      a.setAttribute('href', prefix + '#' + node.id)
    }
  }
  main.remove()
  return { folder, doc, pages, groups, aliases }
}

function navigation(doc, groups, path, page, up) {
  const chapters = doc.querySelector('#chapters')
  const search = doc.querySelector('nav input')
  search.setAttribute('placeholder', 'Search functions…')
  search.setAttribute('aria-label', 'Search API reference')
  doc.querySelector('nav').setAttribute('aria-label', 'API reference')
  chapters.append(link(doc, up + index, 'API reference', 'chapter'))
  for (const group of groups) {
    const block = element(doc, 'div')
    block.append(link(doc, up + index + '#' + group.id, group.name, 'chapter'))
    for (const { name, href } of group.items) {
      const item = link(doc, up + href, name)
      if (href === path) item.setAttribute('aria-current', 'page')
      block.append(item)
    }
    chapters.append(block)
  }
  const aside = doc.querySelector('aside')
  aside.setAttribute('aria-label', 'On this page')
  aside.append(element(doc, 'small', 'On this page'))
  for (const h of page.querySelectorAll('h1, h2, h3')) {
    const param = h.parentElement.matches('.param-heading')
    const text = h.matches('h1') && path !== index ? 'Description' : title(h)
    aside.append(link(doc, '#' + h.id, text, param ? 'minor' : 'chapter'))
  }
}

function render({ folder, doc, pages, groups, aliases }, manuals) {
  const root = join(dist, folder)
  for (const [path, page] of pages) {
    const shell = doc.cloneNode(true)
    const up = '../'.repeat(path.split('/').length - 1)
    if (path) {
      shell.body.classList.add('api')
      shell.title = page.querySelector('h1').textContent + ' · ' + doc.title
      shell.querySelector('.brand').setAttribute('href', './')
      for (const node of shell.querySelectorAll('[href], [src]')) {
        const attr = node.hasAttribute('href') ? 'href' : 'src'
        let url = node.getAttribute(attr)
        if (/^(?:https?:|#)/.test(url)) continue
        if (node.closest('.version')) {
          const other = relative(dist, resolve(root, url, '..'))
          const available = manuals.has(other)
            ? manuals.get(other).pages.has(path)
            : existsSync(join(dist, other, path, 'index.html'))
          url = url.replace(/index\.html$/, available ? path : index)
          if (available) node.dataset.samePage = 'true'
        }
        node.setAttribute(attr, up + url)
      }
      navigation(shell, groups, path, page, up)
    } else {
      // Preserve bookmarks created by the original single-page manual.
      const legacy = element(shell, 'script')
      legacy.type = 'application/json'
      legacy.id = 'api-bookmarks'
      legacy.textContent = JSON.stringify(Object.fromEntries(aliases))
      shell.body.append(legacy)
    }
    shell.querySelector(path ? '.api-link' : '.guide-link').setAttribute('aria-current', 'page')
    shell.querySelector('aside').before(page)
    const directory = join(root, path)
    mkdirSync(directory, { recursive: true })
    writeFileSync(join(directory, 'index.html'), shell.toString())
  }
  // An incremental build must not leave a removed function online.
  for (const item of readdirSync(join(root, index), { withFileTypes: true })) {
    if (item.isDirectory() && !pages.has(index + item.name + '/')) {
      const file = join(root, index, item.name, 'index.html')
      if (existsSync(file)) unlinkSync(file)
    }
  }
}

const input = JSON.parse(readFileSync(0, 'utf8'))
const manuals = new Map(Object.entries(input).map(([folder, html]) => [folder, split(folder, html)]))
for (const manual of manuals.values()) render(manual, manuals)
