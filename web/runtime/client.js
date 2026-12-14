// One lazy compiler per page. Superseded jobs never replace the current result.
export class Compiler {
  constructor(directory) {
    this.directory = directory.href
    this.sequence = 0
  }

  stop() {
    clearTimeout(this.timer)
    this.worker?.terminate()
    this.worker = null
    this.pending?.({ cancelled: true })
    this.pending = null
  }

  compile(entry, files) {
    this.pending?.({ cancelled: true })
    clearTimeout(this.timer)
    const id = ++this.sequence
    const cold = !this.worker
    this.worker ??= new Worker(new URL('./worker.js', import.meta.url), { type: 'module' })
    return new Promise((resolve) => {
      this.pending = resolve
      const failed = (message) => {
        if (id !== this.sequence) return
        resolve({ error: message })
        this.stop()
      }
      this.worker.onerror = (e) => failed(e.message || 'Could not load Typst. Try again.')
      this.worker.onmessage = ({ data }) => {
        if (data.id !== id) return
        clearTimeout(this.timer)
        this.pending = null
        resolve(data)
        if (data.fatal) this.stop()
      }
      this.timer = setTimeout(
        () => failed('Compilation timed out. Edit or reset to restart Typst.'),
        cold ? 45000 : 7000,
      )
      this.worker.postMessage({ id, entry, files, directory: this.directory })
    })
  }
}
