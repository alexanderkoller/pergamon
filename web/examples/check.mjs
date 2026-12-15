import { chromium } from 'playwright-core'
import { readFileSync } from 'node:fs'
import { unzipSync, strFromU8 } from 'fflate'
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { mkdirSync } from 'node:fs'
mkdirSync('dist', { recursive: true })

const base = process.env.BUILDER_URL || 'http://127.0.0.1:8794/'
const browser = await chromium.launch({ channel: 'chrome' })
try {
  for (const path of ['dev/', '']) {
    const page = await browser.newPage({ viewport: { width: 1370, height: 950 } })
    page.setDefaultTimeout(5000)
    const errors = [],
      requests = []
    page.on('pageerror', (e) => {
      console.error(e.message)
      errors.push(e.message)
    })
    page.on('request', (req) => requests.push(req.url()))
    page.on('response', (r) => {
      if (r.status() >= 400) console.log(r.status(), r.url())
    })
    page.on('console', (m) => {
      if (m.type() === 'error') console.log(m.text().slice(0, 200))
    })
    await page.goto(base + path)
    assert.equal(await page.getByText('Show output', { exact: true }).count(), 0)
    assert(!requests.some(r => r.endsWith('/examples.json')))
    await page.waitForSelector('figure svg use', { state: 'attached' })
    assert.equal(requests.filter(r => r.endsWith('/illustrations.json.gz')).length, 1)
    assert(!requests.some(r => r.endsWith('/sources.json.gz')))
    const symbols = await page.locator('symbol[id]').evaluateAll(nodes => nodes.map(n => n.id))
    assert(symbols.length > 0)
    assert.equal(new Set(symbols).size, symbols.length)
    const builder = page.locator('#top').getByRole('link', { name: 'Style builder' })
    assert.equal(await builder.getAttribute('href'), 'builder/')

    const names = await page
      .locator('[data-example]')
      .evaluateAll((els) => els.map((el) => el.dataset.example))
    assert(names.length >= 16)
    const first = names[0]
    const author = await page.locator('[data-example]').filter({ hasText: /format-fields:[\s\S]*Koller/ }).getAttribute('data-example')
    const example = name => page.locator(`[data-example="${name}"]`)
    assert(!requests.some((r) => r.endsWith('.wasm') || r.endsWith('editor.js')))
    const wait = async (last = null) => {
      await page.waitForFunction((old) => {
        const host = document.querySelector('.playground')
        return (
          host &&
          ((host.dataset.render && host.dataset.render !== old) ||
            !host.querySelector('[role=alert]').hidden)
        )
      }, last)
      const error = await page.locator('.playground [role=alert]').textContent()
      if (await page.isVisible('.playground [role=alert]')) throw Error(error)
    }
    async function openInPlace(name) {
      const box = example(name)
      const before = await box.evaluate(el => {
        window.scrollBy(0, el.getBoundingClientRect().top - innerHeight * 0.55)
        return el.getBoundingClientRect().top
      })
      await box.locator('.try').click()
      await wait()
      const after = await box.evaluate(el => el.getBoundingClientRect().top)
      assert(Math.abs(after - before) < 2, name + ' moved from ' + before + ' to ' + after)
    }
    // Hold the first response so even a fast local build exercises startup.
    let resume
    const gate = new Promise(resolve => { resume = resolve })
    await page.context().route('**/typst_ts_web_compiler_bg.wasm', async route => {
      await gate
      await route.continue()
    })
    const opening = openInPlace(first)
    try {
      await page.waitForSelector('.report progress')
      assert(await page.isEditable('.cm-content'))
    } finally {
      resume()
    }
    await opening
    assert.equal(await page.locator('.report progress').count(), 0)
    assert(requests.some(r => r.endsWith('/sources.json.gz')))
    async function outputOffsets() {
      return page.locator('.playground .output').evaluate(output =>
        ['.report b', '.render img'].map(selector =>
          output.querySelector(selector).getBoundingClientRect().top - output.getBoundingClientRect().top,
        ),
      )
    }
    const offsets = await outputOffsets()
    const render = await page.getAttribute('.playground', 'data-render')
    await page.locator('.cm-content').focus()
    await page.keyboard.press('End')
    await page.keyboard.press('Space')
    assert(await page.isVisible('[data-action=stop]'))
    assert.deepEqual(await outputOffsets(), offsets)
    await wait(render)
    assert.deepEqual(await outputOffsets(), offsets)
    await openInPlace(author)
    await page.click('[data-action=done]')
    assert.equal(requests.filter(r => r.endsWith('/examples.json')).length, 1)
    assert(!requests.some(r => r.endsWith('previews.json.gz')))
    for (const name of names) {
      assert.equal(await example(name).locator('.try').textContent(), 'Try it!')
      await example(name).locator('.try').click()
      await page.waitForSelector('.cm-content')
      assert.deepEqual(await page.locator('.tabs button').allTextContents(), [
        'main.typ',
        'bibliography.bib',
      ])
      const bib = await page.getAttribute('[data-tab=bib]', 'aria-pressed') === 'true'
      assert.match(await page.textContent('.cm-content'), bib ? /@manual/ : /#import /)
      assert((await page.locator('.example-line').count()) > 0, name)
      try {
        await wait()
      } catch (e) {
        console.error(name, e.message)
        errors.push(name)
      }
      if (name === first || name === author)
        await page.screenshot({ path: 'dist/' + (path ? 'dev' : 'release') + '-' + name + '.png' })
      await page.click('[data-action=done]')
    }
    console.log(path || 'release', names.length, 'examples, failed:', errors)
    assert.deepEqual(errors, [])
    assert.equal(requests.filter((r) => r.endsWith('typst_ts_web_compiler_bg.wasm')).length, 1)
    await example(author).locator('.try').click()
    await wait()
    async function replace(text) {
      await page.locator('.cm-content').focus()
      await page.keyboard.press('ControlOrMeta+a')
      await page.keyboard.insertText(text)
    }
    const source = await page.locator('.cm-line').allTextContents()
    assert.match((await page.locator('.example-line').allTextContents()).join(' '), /Koller/)
    await page.locator('.cm-content').focus()
    await page.keyboard.press('Control+Home')
    await page.keyboard.insertText('// before the example\n')
    assert.match((await page.locator('.example-line').allTextContents()).join(' '), /Koller/)
    assert.doesNotMatch(
      (await page.locator('.example-line').allTextContents()).join(' '),
      /before the example/,
    )
    await replace('#unknown()')
    await page.waitForSelector('.playground [role=alert]')
    assert.match(await page.textContent('.playground [role=alert]'), /main.typ · line 1.*unknown/)
    assert(await page.isVisible('.render img'))
    await replace(source.join('\n').replace('format-reference(', 'format-reference(print-doi: true, '))
    await page.waitForSelector('.playground [role=alert]', { state: 'hidden' })
    await page.waitForFunction(() => document.querySelector('.playground').dataset.render > 1)
    await page.click('[data-tab=main]')
    assert.match(await page.textContent('.cm-content'), /print-doi/)
    await page.click('[data-tab=bib]')
    const last = await page.getAttribute('.playground', 'data-render')
    await replace('@book{xy, title={Edited book}, author={Jane Smith}, year={2026}}')
    await wait(last)
    const download = page.waitForEvent('download')
    await page.click('[data-action=download]')
    const archive = await (await download).path()
    const zip = unzipSync(readFileSync(archive))
    execFileSync('python3', [
      '-c',
      [
        'import subprocess,sys,tempfile,zipfile',
        'with tempfile.TemporaryDirectory() as work:',
        '    zipfile.ZipFile(sys.argv[1]).extractall(work)',
        '    subprocess.run(["typst","compile","main.typ"],cwd=work,check=True)',
      ].join('\n'),
      archive,
    ])
    assert.match(strFromU8(zip['main.typ']), /print-doi/)
    assert.match(strFromU8(zip['bibliography.bib']), /Edited book/)
    await page.click('[data-action=done]')
    await example(author).locator('.try').click()
    await wait()
    assert.match(await page.textContent('.cm-content'), /print-doi/)
    await page.click('[data-tab=bib]')
    assert.match(await page.textContent('.cm-content'), /Edited book/)
    await page.click('[data-action=reset]')
    await page.click('[data-action=expand]')
    await page.waitForSelector('dialog[open] .cm-editor')
    await page.screenshot({ path: 'dist/expanded.png' })
    await page.click('[data-action=done]')
    await page.setViewportSize({ width: 390, height: 844 })
    await openInPlace(first)
    await page.screenshot({ path: 'dist/mobile-example.png' })
    assert(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth))
    if (path) {
      await page.goto(new URL(path + 'api/format-reference/', base).href)
      const fields = page.locator('[data-example]').filter({ hasText: 'additional-fields:' })
      await fields.locator('.try').click()
      await wait()
      const lines = await page.locator('.example-line').allTextContents()
      assert.equal(lines.filter(line => line.includes('additional-fields:')).length, 2)
      assert(!lines.join('').includes('#print-bibliography'))
      assert.doesNotMatch(await page.textContent('.cm-content'), /\/\/ (begin|end)/)
    }
    await page.close()
  }
} finally {
  await browser.close()
}
