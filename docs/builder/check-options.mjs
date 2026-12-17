// Compile generated styles as actual imports using the checkout and Typst Universe.
import { readFileSync, mkdtempSync, writeFileSync, unlinkSync, rmdirSync } from 'node:fs'
import { execFileSync } from 'node:child_process'
import { groups, generate } from './controls.js'
import assert from 'node:assert/strict'

const site = process.argv[2] ?? '../../web'
const tmp = mkdtempSync('dist-check-')
try {
  const { versions } = JSON.parse(readFileSync(site + '/_tapa/versions.json'))
  for (const version of versions) {
    const schema = JSON.parse(readFileSync(site + '/' + version + '/builder/schema.json'))
    assert.equal(schema.version, version)
    const pkg = schema.dev ? '/lib.typ' : '@preview/pergamon:' + schema.version
    for (const family of ['authoryear', 'numeric', 'alphabetic']) {
      const controls = groups(schema, family).flatMap((section) => section.controls)
      assert.equal(new Set(controls.map((c) => c.id)).size, controls.length)
      const cases = controls.map((c) => {
        if (c.options) return [...c.options.keys()].filter((v) => v !== c.initial)
        return [
          {
            number: '2',
            checkbox: String(c.initial !== 'true'),
            fields: 'url, subtitle',
            terms: 'Other',
            text: ' / ',
          }[c.kind],
        ]
      })
      const rounds = Math.max(...cases.map((list) => list.length))
      for (let i = 0; i < rounds; i++) {
        const changes = new Map(
          controls.map((c, n) => [c.id, cases[n][i]]).filter(([, v]) => v !== undefined),
        )
        writeFileSync(tmp + '/my-style.typ', generate(family, controls, changes, pkg))
        writeFileSync(
          tmp + '/main.typ',
          [
            '#import "' + pkg + '": *',
            '#import "my-style.typ": my-style',
            '#add-bib-resource(read("../sample.bib"))',
            '#show: refsection.with(style: my-style)',
            '#citep("places", "atlas", "maps", "streets", "voices", "routes", "archive", "index")',
            '#print-bibliography()',
          ].join('\n'),
        )
        execFileSync('typst', ['compile', '--root', '../..', tmp + '/main.typ', '-'], {
          stdio: ['ignore', 'ignore', 'inherit'],
        })
      }
      console.log(pkg, family, controls.length, 'controls,', rounds, 'generated documents passed')
    }
  }
} finally {
  for (const file of ['main.typ', 'my-style.typ']) unlinkSync(tmp + '/' + file)
  rmdirSync(tmp)
}
