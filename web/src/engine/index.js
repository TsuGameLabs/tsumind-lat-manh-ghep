// Engine public entry - exports core primitives for reuse as a small SDK
export { ECS } from './ecs.js'
export { Input } from './input.js'
export { ResolutionScaler } from './scaler.js'
export { SpriteBatch } from './spritebatch.js'
export { loadImage, loadImages, shuffle, formatTime } from './utils.js'
export { buildAtlas } from './atlas.js'

// NOTE: keep this file minimal - other modules live next to it and are ESM-friendly.
