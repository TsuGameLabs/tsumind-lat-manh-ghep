export class ResolutionScaler {
  constructor (canvas, baseW, baseH, opts = {}) {
    this.canvas = canvas; this.baseW = baseW; this.baseH = baseH; this._scale = 1
    this.minScale = (opts && opts.minScale != null) ? Number(opts.minScale) : 0.0001
    this.maxScale = (opts && opts.maxScale != null) ? Number(opts.maxScale) : Infinity
    this.resize = this.resize.bind(this)
    window.addEventListener('resize', this.resize)
    // handle orientation change on mobile
    window.addEventListener('orientationchange', this.resize)
    this.resize()
  }

  resize () {
    // Prefer the documentElement client size on mobile to avoid address-bar
    // fluctuations affecting layout (clientHeight excludes transient browser chrome).
    const vw = document.documentElement.clientWidth || window.innerWidth || 0
    const vh = document.documentElement.clientHeight || window.innerHeight || 0
    // Reserve space for any fixed top UI (e.g. .topbar) so canvas content isn't
    // covered on small screens. If a .topbar exists, subtract its height from
    // available viewport height and shift the canvas center downward by half
    // the topbar height so the visible game area sits below the topbar.
    let reservedTop = 0
    try {
      const tb = document.querySelector('.topbar')
      if (tb && tb.getBoundingClientRect) { const tr = tb.getBoundingClientRect(); reservedTop = tr.height || 0 }
    } catch (e) { reservedTop = 0 }
    const availH = Math.max(0, vh - reservedTop)
    let scale = Math.min(vw / this.baseW, availH / this.baseH)
    scale = Math.max(this.minScale, Math.min(this.maxScale, scale))
    // enforce a maximum scale so the visible canvas height fits below the topbar
    const safeMargin = Math.max(8, Math.round(reservedTop * 0.1))
    try {
      const maxScaleFromHeight = (availH - safeMargin) / this.baseH
      if (Number.isFinite(maxScaleFromHeight) && maxScaleFromHeight > 0) scale = Math.min(scale, maxScaleFromHeight)
    } catch (e) {}
    // support high-DPI: adjust backing store to devicePixelRatio and keep logical units in CSS px
    const dpr = Math.max(1, window.devicePixelRatio || 1)
    // set backing store size in device pixels
    this.canvas.width = Math.round(this.baseW * dpr)
    this.canvas.height = Math.round(this.baseH * dpr)
    // keep CSS size at logical base size so transforms map predictably
    // On narrow screens allow the canvas to be positioned as 'absolute'
    // so the document can scroll to reveal content (fixes cards being
    // clipped by browser UI on small devices). On wider screens keep
    // the canvas fixed to behave like a centered viewport overlay.
    const narrow = (vw <= 520)
    this.canvas.style.position = narrow ? 'absolute' : 'fixed'
    this.canvas.style.left = '50%'
    // compute desired top position in CSS pixels so the canvas sits inside
    // the available area. Use transform-origin at the top so scaling expands
    // downward from `top`.
    const visibleH = Math.round(this.baseH * scale)
    const centeredOffset = Math.round((availH - visibleH) / 2)
    const topPx = reservedTop + Math.max(safeMargin, centeredOffset)
    this.canvas.style.top = topPx + 'px'
    this.canvas.style.transform = `translateX(-50%) scale(${scale})`
    this.canvas.style.transformOrigin = 'top center'
    this.canvas.style.width = this.baseW + 'px'
    this.canvas.style.height = this.baseH + 'px'
    this.canvas.style.zIndex = 1
    // set context transform so drawing uses logical units (1 unit = 1 CSS px)
    try { const ctx = this.canvas.getContext('2d'); if (ctx && typeof ctx.setTransform === 'function') { ctx.setTransform(dpr, 0, 0, dpr, 0, 0); if (typeof ctx.imageSmoothingEnabled !== 'undefined') ctx.imageSmoothingEnabled = true } } catch (e) {}
    // After initial placement, verify the canvas is not overlapped by the topbar
    // or falling outside the viewport. If so, reduce scale iteratively until it fits.
    try {
      const maxIterations = 6
      const margin = Math.max(6, Math.round(reservedTop * 0.06))
      for (let iter = 0; iter < maxIterations; iter++) {
        const rect = this.canvas.getBoundingClientRect()
        const overlapTop = Math.max(0, (reservedTop + margin) - rect.top)
        const overflowBottom = Math.max(0, rect.bottom - (vh - margin))
        if (overlapTop > 0 || overflowBottom > 0) {
          // reduce scale slightly and reapply transform
          scale = Math.max(this.minScale, scale * 0.95)
          const newVisibleH = Math.round(this.baseH * scale)
          const newCenteredOffset = Math.round((availH - newVisibleH) / 2)
          const newTopPx = reservedTop + Math.max(safeMargin, newCenteredOffset)
          this.canvas.style.transform = `translateX(-50%) scale(${scale})`
          this.canvas.style.top = newTopPx + 'px'
          continue
        }
        break
      }
    } catch (e) {}
    this._scale = scale
    // temporary observer: if other page scripts later change layout and
    // cause the canvas to move under the topbar, re-apply top/transform
    try {
      if (this._canvasMo) { try { this._canvasMo.disconnect() } catch (e) {} this._canvasMo = null }
      const canvas = this.canvas
      const reapply = () => {
        try {
          const rect = canvas.getBoundingClientRect()
          const desiredTop = parseInt(canvas.style.top, 10) || 0
          if (rect.top < (reservedTop + safeMargin)) {
            canvas.style.top = (reservedTop + safeMargin) + 'px'
            canvas.style.transform = `translateX(-50%) scale(${this._scale})`
          }
        } catch (e) {}
      }
      const mo = new MutationObserver(() => { try { reapply() } catch (e) {} })
      mo.observe(document.body, { childList: true, subtree: true, attributes: true, attributeFilter: ['style', 'class'] })
      this._canvasMo = mo
      setTimeout(() => { try { if (this._canvasMo) { this._canvasMo.disconnect(); this._canvasMo = null } } catch (e) {} }, 9000)
    } catch (e) {}
  }

  get scale () { return this._scale }
}
