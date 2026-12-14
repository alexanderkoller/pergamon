// Some hosts set Content-Encoding for .gz files, so fetch may already have
// decoded the response. Inspect the bytes to avoid decompressing twice.
export async function readJSON(url) {
  const response = await fetch(url)
  if (!response.ok) throw Error(url + ' failed to load (' + response.status + ')')
  const blob = await response.blob()
  const magic = new Uint8Array(await blob.slice(0, 2).arrayBuffer())
  if (magic[0] !== 0x1f || magic[1] !== 0x8b) return JSON.parse(await blob.text())
  const stream = blob.stream().pipeThrough(new DecompressionStream('gzip'))
  return new Response(stream).json()
}
