import { readJSON } from './gzip.js'
import initCompiler, { TypstCompilerBuilder } from './typst_ts_web_compiler.mjs'
import initRenderer, { TypstRenderer, CreateSessionOptions } from './typst_ts_renderer.mjs'

async function read(path) {
  const response = await fetch(path)
  if (!response.ok) throw Error(path + ' failed to load')
  return new Uint8Array(await response.arrayBuffer())
}

// Keep WASM streaming compilation while counting decoded bytes.
async function loadCompiler() {
  const response = await fetch('./typst_ts_web_compiler_bg.wasm')
  if (!response.ok) throw Error('Could not download Typst')
  const total = 28325178
  if (!total || !response.body) return initCompiler({ module_or_path: response })
  let loaded = 0, last = -1
  const stream = response.body.pipeThrough(new TransformStream({
    transform(chunk, controller) {
      loaded += chunk.byteLength
      const percent = Math.min(100, Math.floor(100 * loaded / total))
      if (percent !== last) postMessage({ progress: percent })
      last = percent
      controller.enqueue(chunk)
    },
    flush() {
      postMessage({ progress: null })
    },
  }))
  return initCompiler({ module_or_path: new Response(stream, { headers: response.headers }) })
}

async function setup(directory) {
  const [engine, graphics, { files, imports }, ...fonts] = await Promise.all([
    loadCompiler(),
    initRenderer({ module_or_path: './typst_ts_renderer_bg.wasm' }),
    readJSON(directory + 'sources.json.gz'),
    ...['Regular', 'Italic', 'Bold', 'BoldItalic'].map(weight =>
      read('./fonts/LibertinusSerif-' + weight + '.otf')),
    ...['', '-Bold', '-Oblique', '-BoldOblique'].map(suffix =>
      read('./fonts/DejaVuSansMono' + suffix + '.ttf')),
  ])
  postMessage({ progress: null })
  const builder = new TypstCompilerBuilder()
  builder.set_dummy_access_model()
  for (const font of fonts) await builder.add_raw_font(font)
  const compiler = await builder.build()
  for (const [path, content] of Object.entries(files)) {
    if (content === null) files[path] = await read(directory + 'assets' + path)
    restore(path)
  }
  function restore(path) {
    const source = files[path]
    if (typeof source === 'string') compiler.add_source(path, source)
    else if (source) compiler.map_shadow(path, source)
    else compiler.unmap_shadow(path)
  }
  const renderer = new TypstRenderer()
  postMessage({ ready: true })
  return { compiler, renderer, engine, graphics, imports, restore, overlays: new Set() }
}

let ready
onmessage = async ({ data: { id, entry, files, directory } }) => {
  try {
    ready ??= setup(directory)
    const { compiler, renderer, engine, graphics, imports, restore, overlays } = await ready
    const start = performance.now()
    // A worker serves multiple projects. Remove the last project's inputs
    // and restore any edition assets that they temporarily shadowed.
    for (const path of overlays) {
      if (!(path in files)) restore(path)
    }
    overlays.clear()
    for (const [path, content] of Object.entries(files)) {
      overlays.add(path)
      let text = content
      if (path.endsWith('.typ')) {
        for (const [spec, dest] of Object.entries(imports)) {
          text = text.replaceAll(JSON.stringify(spec), JSON.stringify(dest))
        }
      }
      compiler.add_source(path, text)
    }
    const { result, diagnostics } = compiler.compile(entry, null, 'vector', 3)
    if (!result) {
      postMessage({ id, error: diagnostics?.[0]?.message || 'Compilation failed', diagnostics })
      return
    }
    const options = new CreateSessionOptions()
    options.format = 'vector'
    options.artifact_content = result
    const session = renderer.create_session(options)
    try {
      // Include body, glyph definitions and CSS. Omit the HTML-only script.
      const svg = renderer.svg_data(session, 1 | 2 | 4)
      const ms = performance.now() - start
      const bytes = engine.memory.buffer.byteLength + graphics.memory.buffer.byteLength
      postMessage({ id, svg, ms, bytes })
    } finally {
      session.free()
    }
  } catch (error) {
    postMessage({ id, error: String(error), fatal: true })
  }
}
