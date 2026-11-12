export function loadImage (path) {
  return new Promise((res, rej) => {
    const img = new Image()
    try { img.decoding = 'async' } catch (e) {}
    img.onload = async () => {
      try { if (typeof img.decode === 'function') await img.decode() } catch (e) {}
      res(img)
    }
    img.onerror = rej
    img.src = path
  })
}
export async function loadImages (paths, concurrency = 6, progress = null) {
  if (!Array.isArray(paths)) return []
  const results = new Array(paths.length).fill(null)
  let idx = 0
  let completed = 0
  const next = async () => {
    while (true) {
      let i
      // pull next index atomically
      i = idx++
      if (i >= paths.length) return
      const p = paths[i]
      try {
        const img = await loadImage(p)
        results[i] = img
      } catch (e) {
        results[i] = null
        console.warn('loadImage failed', p, e)
      }
      completed++
      if (typeof progress === 'function') {
        try { progress(completed, paths.length, p) } catch (e) {}
      }
    }
  }
  const workers = []
  const n = Math.max(1, Math.min(concurrency || 6, paths.length))
  for (let w = 0; w < n; w++) workers.push(next())
  await Promise.all(workers)
  return results
}
export function shuffle (arr) {
  for (let i = arr.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [arr[i], arr[j]] = [arr[j], arr[i]] }
  return arr
}
export function formatTime (ms) { const s = Math.floor(ms / 1000); return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0') }
