export class SpriteBatch {
  constructor (ctx) { this.ctx = ctx; this.groups = new Map() }
  // groupKey optional: allows grouping canvases or blobs without a .src
  add (img, dx, dy, dw, dh, sx = 0, sy = 0, sw = null, sh = null, groupKey = null) {
    const key = groupKey || (img && img.src) || '__inline'
    if (!this.groups.has(key)) this.groups.set(key, [])
    const w = sw || (img?.naturalWidth || dw)
    const h = sh || (img?.naturalHeight || dh)
    this.groups.get(key).push({ img, sx, sy, sw: w, sh: h, dx, dy, dw, dh })
  }

  flush () {
    for (const items of this.groups.values()) {
      for (const it of items) { if (it.img) { try { this.ctx.drawImage(it.img, it.sx, it.sy, it.sw, it.sh, it.dx, it.dy, it.dw, it.dh) } catch (e) {} } }
    }
    this.groups.clear()
  }
}
