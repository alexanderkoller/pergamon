// Injected into local development pages only.
(() => {
  const key = 'pergamon-scroll:' + location.pathname
  const saved = sessionStorage.getItem(key)
  if (saved !== null) {
    sessionStorage.removeItem(key)
    window.addEventListener('load', async () => {
      await document.fonts.ready
      requestAnimationFrame(() => scrollTo({ top: Number(saved), behavior: 'instant' }))
    })
  }
  async function check() {
    try {
      const response = await fetch('/__revision')
      if (response.ok && Number(await response.text()) > REVISION) {
        sessionStorage.setItem(key, scrollY)
        location.reload()
        return
      }
    } catch {
      // Retry after a temporary disconnect.
    }
    setTimeout(check, 500)
  }
  check()
})()
