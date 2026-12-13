// Tidy supplies the signatures. Only presentation and curated Typst expressions live here.
const wrap = {
  '(Round)': 'nn(it => [(#it)])',
  '[Square]': 'nn(it => [[#it]])',
  '⟨Angle⟩': 'nn(it => [⟨#it⟩])',
  None: 'it => it',
}
const typography = {
  Italic: 'it => emph(it)',
  Plain: 'it => it',
  Bold: 'it => strong(it)',
  'Small caps': 'it => smallcaps(it)',
  Quoted: 'nn(it => ["#it"])',
}
const names = {
  'Full name': '"{given} {family}"',
  'Family, given': '"{family}, {given}"',
  'Initial first': '"{g}. {family}"',
  'Family, initial': '"{family}, {g}."',
  'Family only': '"{family}"',
}
const lists = [
  ['list-middle-delim', 'Between names'],
  ['list-end-delim-two', 'Two names'],
  ['list-end-delim-many', 'Before last of three or more'],
]
const lengths = [
  ['maxnames', 'Show all names up to'],
  ['minnames', 'Keep when shortened'],
]
const citation = [
  ['format-parens', 'Enclosure', wrap],
  ['compact', 'Compress number ranges'],
  ['compact-separator', 'Range separator', { 'En dash': '[--]', Hyphen: '"-"', 'Em dash': '"—"' }],
  ['labelalpha', 'Letters per single author'],
  ['maxalphanames', 'Maximum authors'],
  ['minalphanames', 'Keep when shortened'],
  ['labelalphaothers', 'Truncation symbol'],
  ['merge-citations', 'Merge works by the same author'],
  ['author-year-separator', 'Author and year'],
  ['citation-separator', 'Between citations'],
  ['merge-separator', 'Between merged years'],
  ...lengths,
]
const citationDetails = [
  ['prefix-separator', 'After prefix'],
  ['suffix-separator', 'Before suffix'],
  ...lists,
  ['missing-citation', 'Missing keys', { Placeholder: '"placeholder"', Error: '"error"' }],
]
const references = {
  References: [
    ['print-date-after-authors', 'Year after authors'],
    ['link-titles', 'Link titles'],
    ['print-doi', 'Show DOI'],
    ['print-url', 'Show URL'],
    ['print-isbn', 'Show ISBN'],
    ['print-eprint', 'Show eprint'],
    [
      'print-identifiers',
      'Prefer available identifier',
      {
        None: '()',
        'DOI, then URL': '("doi", "url")',
        'URL, then DOI': '("url", "doi")',
        'DOI, eprint, URL': '("doi", "eprint", "url")',
      },
    ],
  ],
  'Names & lists': [
    ['name-format', 'Name order', names],
    ...lengths,
    ...lists,
    ['use-author', 'Use authors'],
    ['use-editor', 'Use editors'],
    ['use-translator', 'Use translators'],
    ['author-type-delim', 'Before role'],
  ],
  'Titles & typography': [
    [
      'format-title',
      'Entry title',
      {
        Plain: '(ref, title, opts) => title',
        Italic: '(ref, title, opts) => emph(title)',
        Bold: '(ref, title, opts) => strong(title)',
        Quoted: '(ref, title, opts) => (opts.format-quotes)(title)',
      },
    ],
    ['format-journaltitle', 'Journal', typography],
    ['format-booktitle', 'Book containing a chapter', typography],
    ['format-issuetitle', 'Issue', typography],
    ['format-maintitle', 'Multi-volume work', typography],
    [
      'format-quotes',
      'Quotation marks',
      {
        '“Double”': 'nn(it => ["#it"])',
        '‘Single’': 'nn(it => [‘#it’])',
        '«French»': 'nn(it => [«#it»])',
        None: 'it => it',
      },
    ],
    ['subtitlepunct', 'Before subtitle'],
  ],
  Punctuation: [
    ['format-parens', 'Parentheses', wrap],
    ['format-brackets', 'Brackets', wrap],
    ['volume-number-separator', 'Volume and issue'],
    ['bibpagespunct', 'Before pages'],
    ['bibeidpunct', 'Before article ID'],
    ['period', 'Between blocks', { Comma: '","', Semicolon: '";"', Colon: '":"', 'Middle dot': '"·"' }],
    ['comma', 'Between fields'],
  ],
  'Language & fields': [
    ['bibstring-style', 'Term length', { Long: '"long"', Short: '"short"' }],
    ['bibstring', 'Custom terms', 'terms'],
    ['suppress-fields', 'Hide fields', 'fields'],
    ['show-date-times', 'Show time of day'],
    ['show-date-seconds', 'Include seconds'],
    ['show-date-timezones', 'Include time zone'],
  ],
}

export const terms = {
  andothers: 'et al.',
  in: 'In:',
  editor: 'Editor',
  pages: 'Pages',
  nodate: 'No date',
}

// Map a value from the UI or a shared URL to a closed set of expressions or quoted literals.
export function encode(control, value) {
  const { kind, options } = control
  if (typeof value !== 'string' || value.length > 120 || /[\x00-\x1f]/.test(value)) return
  if (kind === 'select') return options.get(value)
  if (kind === 'checkbox') return ['true', 'false'].includes(value) ? value : undefined
  if (kind === 'number') return /^[1-9]\d{0,3}$/.test(value) ? value : undefined
  if (kind === 'fields') {
    const keys = value
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean)
    if (keys.length && keys.every((s) => /^[a-z][a-z0-9_-]*$/.test(s)))
      return '(' + keys.map((s) => JSON.stringify(s)).join(', ') + ',)'
    return
  }
  if (kind === 'terms') return JSON.stringify(control.term) + ': ' + JSON.stringify(value)
  return JSON.stringify(value)
}

export function groups(schema, family) {
  const result = []
  function add(scope, title, entries) {
    const fn = scope === 'reference' ? 'format-reference' : 'format-citation-' + family
    const controls = []
    for (const [key, label, choices] of entries) {
      const arg = schema.functions[fn][key]
      if (!arg) continue
      const raw = arg.default
      let kind =
        choices ||
        (arg.types.includes('bool') ? 'checkbox' : arg.types.includes('int') ? 'number' : 'text')
      let initial = raw === 'none' ? '' : raw
      let options
      if (typeof choices === 'object') {
        kind = 'select'
        options = new Map(Object.entries(choices))
        initial = [...options.keys()].find((name) => options.get(name) === raw)
        if (!initial) {
          initial = key === 'name-format' ? 'Full name with affixes' : 'Default'
          options = new Map([[initial, raw], ...options])
        }
      } else if (kind === 'text') initial = JSON.parse(raw)
      const base = {
        scope,
        fn,
        key,
        label,
        kind,
        options,
        initial,
        doc: arg.description,
        raw,
        id: scope + '.' + key,
      }
      if (kind === 'terms') {
        for (const [term, caption] of Object.entries(terms)) {
          if (scope === 'citation' && !['andothers', 'nodate'].includes(term)) continue
          controls.push({ ...base, term, label: caption, id: base.id + '.' + term, initial: '' })
        }
      } else controls.push(base)
    }
    if (controls.length) result.push({ title, controls })
  }
  const brackets = ['format-brackets', 'Brackets', wrap]
  const authorYear = family === 'authoryear'
  add('citation', 'Citations', authorYear ? citation : [brackets, ...citation])
  add('reference', 'References', references.References)
  add('citation', 'More citation options', [
    ...(authorYear ? [brackets] : []),
    ...citationDetails,
    ...references['Language & fields'].slice(0, 2),
  ])
  for (const [title, entries] of Object.entries(references)) {
    if (title !== 'References') add('reference', title, entries)
  }
  return result
}

export function generate(family, controls, changes, pkg, literal = false) {
  const factory = family + '-style'
  const args = []
  let helper = false
  for (const scope of ['citation', 'reference']) {
    const fields = [],
      strings = []
    for (const c of controls) {
      if (c.scope !== scope || !changes.has(c.id)) continue
      const expr = encode(c, changes.get(c.id))
      if (expr === undefined) throw Error('Invalid value for ' + c.label)
      if (c.term) strings.push(expr)
      else fields.push(c.key + ': ' + expr)
      if (expr.startsWith('nn(')) helper = true
    }
    if (strings.length) fields.push('bibstring: (' + strings.join(', ') + ',)')
    if (literal && scope === 'reference') fields.push('eval-mode: none')
    if (fields.length) args.push('  ' + scope + ': (\n    ' + fields.join(',\n    ') + ',\n  ),')
  }
  const body = args.length ? '\n' + args.join('\n') + '\n' : ''
  return (
    '#import "' +
    pkg +
    '": ' +
    factory +
    (helper ? ', nn' : '') +
    '\n\n#let my-style = ' +
    factory +
    '(' +
    body +
    ')\n'
  )
}
