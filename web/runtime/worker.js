import initCompiler, { TypstCompilerBuilder } from './typst_ts_web_compiler.mjs'
import initRenderer, { TypstRenderer, CreateSessionOptions } from './typst_ts_renderer.mjs'

async function read(path) {
  const response = await fetch(path)
  if (!response.ok) throw Error(path + ' failed to load')
  return new Uint8Array(await response.arrayBuffer())
}

async function setup(directory) {
  const [engine, graphics, files, plugin, ...fonts] = await Promise.all([
    initCompiler({ module_or_path: './typst_ts_web_compiler_bg.wasm' }),
    initRenderer({ module_or_path: './typst_ts_renderer_bg.wasm' }),
    fetch(directory + 'sources.json').then((r) => r.json()),
    read(directory + 'citegeist.wasm'),
    ...['Regular', 'Italic', 'Bold', 'BoldItalic'].map((weight) =>
      read('../fonts/LibertinusSerif-' + weight + '.otf'),
    ),
  ])
  const builder = new TypstCompilerBuilder()
  builder.set_dummy_access_model()
  for (const font of fonts) await builder.add_raw_font(font)
  const compiler = await builder.build()
  for (const [path, content] of Object.entries(files)) {
    if (content === null) compiler.map_shadow(path, plugin)
    else compiler.add_source(path, content)
  }
  return { compiler, renderer: new TypstRenderer(), engine, graphics }
}

let ready
onmessage = async ({ data: { id, entry, files, directory } }) => {
  try {
    ready ??= setup(directory)
    const { compiler, renderer, engine, graphics } = await ready
    const start = performance.now()
    for (const [path, content] of Object.entries(files)) compiler.add_source(path, content)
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
