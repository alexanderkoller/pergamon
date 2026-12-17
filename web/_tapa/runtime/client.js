// One lazy compiler per page. Superseded jobs never replace the current result.
export class Compiler {
  constructor(directory) {
    this.directory = directory.href
    this.sequence = 0
  }

  // Display progress only for a slow first load. The status slot is already
  // reserved in both the manual and the builder.
  showLoading(status) {
    clearTimeout(this.delay)
    this.bar = null
    if (this.ready) return
    status.textContent = 'Loading Typst…'
    this.delay = setTimeout(() => {
      this.bar = document.createElement('progress')
      this.bar.max = 100
      this.bar.setAttribute('aria-label', 'Loading Typst')
      this.bar.style.cssText = 'width:5em;vertical-align:middle;accent-color:#086760'
      status.replaceChildren(this.bar, document.createTextNode(''))
      this.updateProgress(this.percent)
    }, 250)
  }

  updateProgress(percent) {
    this.percent = percent
    if (!this.bar?.isConnected) return
    if (percent == null) this.bar.removeAttribute('value')
    else this.bar.value = percent
    this.bar.nextSibling.data = percent == null ? ' Typst' : ' ' + percent + '%'
  }

  cancelPending() {
    if (this.pending) this.stop()
  }

  stop() {
    clearTimeout(this.delay)
    this.ready = false
    this.percent = null
    this.bar = null
    clearTimeout(this.timer)
    this.worker?.terminate()
    this.worker = null
    this.pending?.({ cancelled: true })
    this.pending = null
  }

  compile(entry, files, status) {
    this.pending?.({ cancelled: true })
    clearTimeout(this.timer)
    const id = ++this.sequence
    const cold = !this.ready
    this.worker ??= new Worker(new URL('./worker.js', import.meta.url), { type: 'module' })
    this.showLoading(status)
    return new Promise((resolve) => {
      this.pending = resolve
      const failed = (message) => {
        if (id !== this.sequence) return
        resolve({ error: message })
        this.stop()
      }
      this.worker.onerror = (e) => failed(e.message || 'Could not load Typst. Try again.')
      this.worker.onmessage = ({ data }) => {
        // Startup belongs to the worker, even if an edit superseded its first job.
        if ('progress' in data) return this.updateProgress(data.progress)
        if (data.ready) {
          this.ready = true
          clearTimeout(this.delay)
          this.bar = null
          status.textContent = 'Compiling…'
          return
        }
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
