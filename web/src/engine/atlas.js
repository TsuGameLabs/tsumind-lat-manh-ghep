export function buildAtlas (frontImages, tileW, tileH, maxAtlasWidth = 4096) {
  if (!frontImages || !frontImages.length) return null
  const cols = Math.max(1, Math.floor(maxAtlasWidth / tileW))
  const rows = Math.ceil(frontImages.length / cols)
  const atlasW = Math.min(frontImages.length, cols) * tileW
  const atlasH = rows * tileH
  let atlasCanvas
  if (typeof OffscreenCanvas !== 'undefined') {
    atlasCanvas = new OffscreenCanvas(atlasW, atlasH)
  } else {
    atlasCanvas = document.createElement('canvas'); atlasCanvas.width = atlasW; atlasCanvas.height = atlasH
  }
  const actx = atlasCanvas.getContext('2d')
  const frames = new Map()
  for (let i = 0; i < frontImages.length; i++) {
    const img = frontImages[i]; const r = Math.floor(i / cols); const c = i % cols; const x = c * tileW; const y = r * tileH
    try { if (img && img.complete) actx.drawImage(img, x, y, tileW, tileH) } catch (e) {}
    frames.set((img && img.src) || (`front-${i}`), { x, y, w: tileW, h: tileH })
  }
  return { canvas: atlasCanvas, frames }
}
