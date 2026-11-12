export class ECS {
  constructor () {
    this._next = 1
    this.components = new Map()
  }

  createEntity () { return this._next++ }
  removeEntity (e) { for (const m of this.components.values()) m.delete(e) }
  addComponent (e, name, data) { if (!this.components.has(name)) this.components.set(name, new Map()); this.components.get(name).set(e, data) }
  getComponent (e, name) { return this.components.get(name)?.get(e) }
  removeComponent (e, name) { this.components.get(name)?.delete(e) }
  * entitiesWith (...names) {
    const first = this.components.get(names[0]) || new Map()
    for (const [entity] of first) {
      let ok = true; const out = { entity }
      for (const n of names) { const c = this.components.get(n)?.get(entity); if (!c) { ok = false; break } out[n] = c }
      if (ok) yield out
    }
  }
}
