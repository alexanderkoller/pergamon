import { chromium } from 'playwright-core'
import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import assert from 'node:assert/strict'

const browser = await chromium.launch({ channel: 'chrome' })
const normalize = (text) => text.replace(/\s/g, '').normalize('NFKC')
const template = readFileSync('preview.typ', 'utf8')
  .replace('#import "/src/bibtypst.typ": load-bibliography', '')
  .replace(
    /#let custom[\s\S]*?#refsection/,
    '#let keys = ("places","atlas","maps","streets")\n#let custom = ""\n#add-bib-resource(read("/docs/builder/sample.bib"))\n#refsection',
  )
const base = process.env.BUILDER_URL || 'http://127.0.0.1:8798/'
try {
  const { latest } = await fetch(base + '_tapa/versions.json').then(r => r.json())
  for (const prefix of ['', 'dev/']) {
    const page = await browser.newPage({ viewport: { width: 1280, height: 960 } })
    await page.addInitScript(() => {
      const create = URL.createObjectURL
      URL.createObjectURL = (blob) => {
        window.svg = blob.text()
        return create(blob)
      }
    })
    page.on('pageerror', console.error)
    page.on('console', (m) => {
      if (m.type() === 'error') console.log(m.text().slice(0, 200))
    })
    page.setDefaultTimeout(4000)
    await page.goto(base + prefix + 'builder/')
    async function check(action, compare = true) {
      const last = await page.getAttribute('output', 'data-id')
      await action?.()
      await page.waitForFunction((last) => {
        const current = document.querySelector('output').dataset.id
        return (current && current !== last) || !document.querySelector('#error').hidden
      }, last)
      assert.equal(await page.isVisible('#error'), false, await page.textContent('#error'))
      const text = await page.evaluate(async () => {
        const doc = new DOMParser().parseFromString(await window.svg, 'image/svg+xml')
        return Array.from(doc.querySelectorAll('.tsel'), (el) => el.textContent).join('')
      })
      if (compare) {
        const source = await page.textContent('#source')
        const pkg = JSON.parse(source.split(': ')[0].slice(8))
        assert.equal(
          pkg,
          prefix || !latest ? '/lib.typ' : '@preview/pergamon:' + latest,
        )
        const input = template
          .replace('"/lib.typ"', JSON.stringify(pkg))
          .replace('#import "my-style.typ": my-style', () => source)
        const pdf = execFileSync('typst', ['compile', '--root', '../..', '--format', 'pdf', '-', '-'], {
          input,
        })
        const native = execFileSync('pdftotext', ['-', '-'], { input: pdf, encoding: 'utf8' })
        assert.equal(normalize(text), normalize(native))
      }
      return text
    }
    const first = await check()
    await page.screenshot({ path: 'dist/' + (prefix ? 'dev' : 'root') + '.png' })
    const citation = page.locator('#citation')
    const reference = page.locator('#reference')
    const paper = page.locator('section')
    assert((await citation.boundingBox()).x < (await paper.boundingBox()).x)
    assert((await reference.boundingBox()).x > (await paper.boundingBox()).x)
    // Collapsing at the scroll limit must leave the toggle under the pointer.
    for (const width of [1280, 1024, 768, 390, 320]) {
      await page.setViewportSize({ width, height: 800 })
      if (width <= 1080) {
        await page.click('[data-target=citation]')
        assert(await citation.isVisible() && !await reference.isVisible())
        await page.fill('#search', 'journal')
        assert(!await citation.isVisible() && await reference.isVisible())
        await page.fill('#search', '')
        await page.click('[data-target=citation]')
        await page.click('[data-target=reference]')
      }
      assert(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth))
      const last = reference.locator('summary').last()
      await last.evaluate((el) => {
        el.parentElement.open = true
        el.scrollIntoView({ block: 'center' })
      })
      const position = () => last.evaluate((el) => {
        const { x, y, width } = el.getBoundingClientRect()
        return [x, y, width]
      })
      const before = await position()
      await last.click()
      assert.deepEqual(await position(), before)
      await last.press('Enter')
      assert.deepEqual(await position(), before)
      assert(await page.evaluate(() =>
        [...document.querySelectorAll('aside, section, nav, .toolbar')].every(
          (el) => el.scrollWidth <= el.clientWidth,
        ),
      ))
      await last.click()
      await page.evaluate(() => {
        window.scrollTo(0, 0)
        for (const side of document.querySelectorAll('aside')) side.scrollTop = 0
      })
    }
    await page.setViewportSize({ width: 1280, height: 960 })
    const headings = page.locator('[data-scope]:has(details:not([hidden])) h2')
    await page.fill('#search', 'no such option')
    assert.equal(await page.locator('aside p:visible').count(), 2)
    await page.fill('#search', 'maxnames')
    assert.deepEqual((await headings.allTextContents()).map(text => text.trim()), ['Citation style', 'Reference style'])
    for (const scope of ['citation', 'reference']) {
      const group = page.locator('[data-scope="' + scope + '"]')
      assert(await group.locator('[name="' + scope + '.maxnames"]').isVisible())
      assert.equal(await group.locator('[name]:not([name^="' + scope + '."])').count(), 0)
    }
    await page.fill('#search', 'journal')
    assert(await citation.locator('p').isVisible())
    assert(!await reference.locator('p').isVisible())
    assert.deepEqual((await headings.allTextContents()).map(text => text.trim()), ['Reference style'])
    await page.fill('#search', '')
    const toggle = (name) => () => page.locator('[name="' + name + '"]').click()
    for (const fragment of ['Chen et al.', '2022b', 'p. 12', 'e17', 'Public space', '2403.01234',
      'Translated', 'City Histories', 'Walking Lisbon', 'Amal Idris', 'Seoul', 'n.d.']) {
      assert(normalize(first).includes(normalize(fragment)), fragment)
    }
    assert.doesNotMatch(await check(toggle('reference.print-eprint')), /2403\.01234/)
    assert.match(await check(toggle('reference.print-isbn')), /978-0-123456-47-2/)
    assert.match(await check(toggle('reference.print-url')), /example\.org/)
    if (prefix) {
      await page.fill('#search', 'show-date')
      await check(toggle('reference.show-date-times'))
      await check(toggle('reference.show-date-seconds'))
      const timed = await check(toggle('reference.show-date-timezones'))
      assert.match(normalize(timed), /09:30:15\+09:00/)
      await page.fill('#search', '')
    }
    assert.equal(await check(() => page.click('#reset')), first)
    await check(toggle('citation.merge-citations'))
    await check(() => page.selectOption('#family', 'numeric'))
    assert.match(await check(toggle('citation.compact')), /\[1–4\]/)
    await check(() => page.selectOption('#family', 'alphabetic'))
    await check(() => page.fill('[name="citation.labelalpha"]', '1'))
    await check(toggle('reference.print-doi'))
    await check(toggle('reference.print-date-after-authors'))
    await check(() => page.selectOption('[name="citation.format-brackets"]', '(Round)'))
    const source = await page.textContent('#source')
    const download = page.waitForEvent('download')
    await page.click('#download')
    assert.equal(readFileSync(await (await download).path(), 'utf8'), source)
    await page.reload()
    await page.waitForSelector('output[data-id]')
    assert.equal(await page.textContent('#source'), source)
    await check(() => page.click('#reset'))
    assert.equal(await check(() => page.selectOption('#family', 'authoryear')), first)
    await page.click('[data-panel=data]')
    await page.fill('#bib', '@book{a, title = {New Book}, author = {Rita Dale}, year = {1998}}')
    assert.match(await check(() => page.click('#apply'), false), /New Book/)
    assert(!page.url().includes('Dale'))
    await page.click('[data-panel=data]')
    assert.equal(await check(() => page.click('#sample')), first)
    await page.click('[data-panel=data]')
    await page.fill('#bib', 'no entries here')
    await page.click('#apply')
    await page.waitForSelector('#error')
    await page.click('[data-panel=data]')
    await page.click('#sample')
    await page.waitForSelector('#preview')
    await page.fill('#search', 'journal')
    await check(() => page.selectOption('[name="reference.format-journaltitle"]', 'Bold'))
    await page.fill('#search', '')
    await check(() => page.click('#reset'))
    await page.setViewportSize({ width: 390, height: 844 })
    assert(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth))
    await page.screenshot({ path: 'dist/mobile.png' })
    await page.locator('[name="reference.print-isbn"]').evaluate((el) =>
      el.scrollIntoView({ block: 'center' }),
    )
    await page.click('[data-panel=code]')
    const code = await page.locator('#code').boundingBox()
    assert(code.y >= (await page.locator('header').boundingBox()).height && code.y < 844)
    await page.click('#code a[href$="#customizing-style"]')
    await page.waitForSelector('#customizing-style')
    assert.equal(page.url(), base + prefix + '#customizing-style')
    console.log(prefix || 'root', 'passed')
    await page.close()
  }
} finally {
  await browser.close()
}
