export class Input {
  constructor (canvas) {
    this.canvas = canvas
    this.handlers = { pointerdown: [] }
    // attach pointer/touch/mouse listeners with passive:false when possible
    const addOpts = (() => { try { return { passive: false } } catch (e) { return false } })()
    if ('onpointerdown' in window) { canvas.addEventListener('pointerdown', e => this._onPointerDown(e), addOpts) } else { canvas.addEventListener('touchstart', e => this._onPointerDown(e), addOpts); canvas.addEventListener('mousedown', e => this._onPointerDown(e), false) }
  }

  onPointerDown (fn) { this.handlers.pointerdown.push(fn) }
  _onPointerDown (e) {
    // normalize event and prevent scrolling where possible
    try { if (e && typeof e.preventDefault === 'function') e.preventDefault() } catch (err) {}
    const r = this.canvas.getBoundingClientRect()
    // handle touch events
    let clientX = e.clientX; let clientY = e.clientY
    if (e.touches && e.touches[0]) { clientX = e.touches[0].clientX; clientY = e.touches[0].clientY }
    // compute CSS scale applied by ResolutionScaler: ratio between bounding rect and the canvas CSS width
    const cssWidth = parseFloat(this.canvas.style.width) || this.canvas.clientWidth || r.width
    const cssHeight = parseFloat(this.canvas.style.height) || this.canvas.clientHeight || r.height
    const scaleX = (r.width && cssWidth) ? (r.width / cssWidth) : 1
    const scaleY = (r.height && cssHeight) ? (r.height / cssHeight) : 1
    // map pointer to logical canvas coordinates (pre-transform units)
    const x = (clientX - r.left) / scaleX
    const y = (clientY - r.top) / scaleY
    for (const h of this.handlers.pointerdown) try { h({ x, y, original: e }) } catch (err) {}
  }
}
