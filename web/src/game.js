import { ECS, Input, ResolutionScaler, SpriteBatch, loadImage, loadImages, shuffle, formatTime, buildAtlas } from './engine/index.js'

const canvas = document.getElementById('gameCanvas')
const hud = document.getElementById('hud')
const btnRestart = document.getElementById('btnRestart')
const movesEl = document.getElementById('moves')
const timeEl = document.getElementById('time')
const scoreEl = document.getElementById('score')
const movesVal = document.getElementById('movesVal')
const timeVal = document.getElementById('timeVal')
const scoreVal = document.getElementById('scoreVal')
const btnSettingsGlobal = document.getElementById('btnSettings')
const settingsPanelGlobal = document.getElementById('settings')
const preloader = document.getElementById('preloader')
const preloadBar = document.getElementById('preloadBar')
const preloadText = document.getElementById('preloadText')
const inpPlayerName = document.getElementById('inpPlayerName')
const chkSfxEnable = document.getElementById('chkSfxEnable')
const inpSfxVolume = document.getElementById('inpSfxVolume')
const btnShowHighscores = document.getElementById('btnShowHighscores')
const saveConfirmModal = document.getElementById('saveConfirmModal')
const saveConfirmText = document.getElementById('saveConfirmText')
const btnReturnHome = document.getElementById('btnReturnHome')
const btnResumeSaved = document.getElementById('btnResumeSaved')
const restartConfirmModal = document.getElementById('restartConfirmModal')
const restartConfirmText = document.getElementById('restartConfirmText')
const btnCancelRestart = document.getElementById('btnCancelRestart')
const btnConfirmRestart = document.getElementById('btnConfirmRestart')

let playerName = localStorage.getItem('lat-manh-ghep:playerName') || ''
let sfxGain = null
let pendingEntry = null

const GAME_W = 1024; const GAME_H = 768
let scaler = null
const ctx = canvas.getContext('2d', { alpha: false })
const ecs = new ECS()
const input = new Input(canvas)
const batch = new SpriteBatch(ctx)

let config = { grid_size: { rows: 4, cols: 4 }, flip_duration: 300, match_delay: 1000, theme: 'animals' }

const LEVEL_FLOW = [
  { name: 'Làm quen', rows: 2, cols: 3, theme: 'animals', flip_duration: 360, match_delay: 1050, pointsPerMatch: 10, penaltyPerMismatch: 0 },
  { name: 'Ghi nhớ', rows: 2, cols: 4, theme: 'animals', flip_duration: 340, match_delay: 1000, pointsPerMatch: 12, penaltyPerMismatch: 0 },
  { name: 'Tập trung', rows: 3, cols: 4, theme: 'animals', flip_duration: 320, match_delay: 940, pointsPerMatch: 14, penaltyPerMismatch: 1 },
  { name: 'Nhanh mắt', rows: 4, cols: 4, theme: 'numbers', flip_duration: 300, match_delay: 880, pointsPerMatch: 16, penaltyPerMismatch: 1 },
  { name: 'Bứt tốc', rows: 4, cols: 5, theme: 'numbers', flip_duration: 270, match_delay: 820, pointsPerMatch: 18, penaltyPerMismatch: 2 },
  { name: 'Cao thủ', rows: 4, cols: 6, theme: 'abstract', flip_duration: 250, match_delay: 760, pointsPerMatch: 20, penaltyPerMismatch: 2 },
  { name: 'Siêu trí nhớ', rows: 6, cols: 6, theme: 'abstract', flip_duration: 230, match_delay: 700, pointsPerMatch: 24, penaltyPerMismatch: 3 }
]

let currentLevelIndex = 0

function levelKey (index = currentLevelIndex) {
  return `level-${Math.max(0, index) + 1}`
}

function getCurrentLevel () {
  return LEVEL_FLOW[currentLevelIndex] || LEVEL_FLOW[0]
}

function applyLevelPreset (index) {
  currentLevelIndex = Math.max(0, Math.min(index, LEVEL_FLOW.length - 1))
  const level = getCurrentLevel()
  config.grid_size = { rows: level.rows, cols: level.cols }
  config.flip_duration = level.flip_duration
  config.match_delay = level.match_delay
  config.pointsPerMatch = level.pointsPerMatch
  config.penaltyPerMismatch = level.penaltyPerMismatch
  config.theme = level.theme
  updateLevelUI()
}

function updateLevelUI () {
  const level = getCurrentLevel()
  const levelVal = document.getElementById('latLevelVal')
  const levelName = document.getElementById('latLevelName')
  const levelGrid = document.getElementById('latLevelGrid')
  const selTheme = document.getElementById('selTheme')
  if (levelVal) levelVal.textContent = String(currentLevelIndex + 1)
  if (levelName) levelName.textContent = level.name
  if (levelGrid) levelGrid.textContent = `${level.rows}x${level.cols}`
  if (selTheme) selTheme.value = config.theme || level.theme
}

// Backward-compatible wrapper for old size keys.
function applyDifficultyPreset (key) {
  try {
    if (!key) return
    if (key === '2x4') {
      applyLevelPreset(1)
    } else if (key === '4x4') {
      applyLevelPreset(3)
    } else if (key === '6x6') {
      applyLevelPreset(6)
    } else if (String(key).startsWith('level-')) {
      const nextIndex = Math.max(0, parseInt(String(key).replace('level-', ''), 10) - 1)
      applyLevelPreset(nextIndex)
    }
  } catch (e) {}
}
const assets = { back: null, fronts: [] }

// Cached array of entities for fast iteration (reduces generator overhead)
const entities = []
const spriteCache = new Map()
const atlasMap = new Map()
// whether to cache rotated fronts once (improves runtime for low-end devices)
let rotateCacheEnabled = false

// Helpers for highscores difficulty button group
function getSelectedHSDifficulty () {
  try { const b = document.querySelector('.hs-diff-btn.active'); if (b) return b.getAttribute('data-diff') } catch (e) {}
  return levelKey()
}
function setActiveHSDifficulty (diff) {
  try {
    const btns = document.querySelectorAll('.hs-diff-btn')
    let matched = false
    btns.forEach(b => {
      try {
        const active = b.getAttribute('data-diff') === diff
        if (active) matched = true
        b.classList.toggle('active', active)
      } catch (e) {}
    })
    if (!matched && btns[0]) {
      btns[0].setAttribute('data-diff', diff)
      btns[0].textContent = diff && diff.startsWith('level-') ? `Level ${diff.replace('level-', '')}` : diff
      btns[0].classList.add('active')
    }
  } catch (e) {}
}

// Helpers for highscores theme buttons
function getSelectedHSTheme () { try { const b = document.querySelector('.hs-theme-btn.active'); if (b) return b.getAttribute('data-theme') } catch (e) {} return (config.theme || 'animals') }
function setActiveHSTheme (theme) { try { const btns = document.querySelectorAll('.hs-theme-btn'); btns.forEach(b => { try { if (b.getAttribute('data-theme') === theme) b.classList.add('active'); else b.classList.remove('active') } catch (e) {} }) } catch (e) {} }

const state = { first: null, second: null, lock: false, moves: 0, startTime: null, elapsed: 0, matchedPairs: 0, totalPairs: 0, comparing: false, pendingUnflipUntil: null, score: 0, finished: false }
let _prevMoves = -1; let _prevScore = -1; let _prevTimeText = ''

init()

async function init () {
  try { const c = await fetch('./config.json').then(r => r.json()); config = { ...config, ...c } } catch (e) { console.warn('config load failed', e) }
  applyLevelPreset(0)
  // show preloader while assets download
  try {
    if (preloader) preloader.style.display = 'flex'
    await loadAssets(function (loaded, total, src) { if (preloadBar) { preloadBar.style.width = Math.round((loaded / total) * 100) + '%' } if (preloadText) preloadText.innerText = `Đang tải ${loaded}/${total}` })
  } finally { if (preloader) preloader.style.display = 'none' }
  // initialize settings UI values
  if (inpPlayerName) inpPlayerName.value = playerName || ''
  if (inpSfxVolume) inpSfxVolume.value = (config.sfxVolume != null) ? config.sfxVolume : 0.22
  // create scaler with optional limits from config
  const scOpts = (config && config.scaler) ? { minScale: config.scaler.minScale, maxScale: config.scaler.maxScale } : { minScale: 0.35, maxScale: 2 }
  try { scaler = new ResolutionScaler(canvas, GAME_W, GAME_H, scOpts) } catch (e) { try { scaler = new ResolutionScaler(canvas, GAME_W, GAME_H) } catch (err) {} }
  startNewGame()
  input.onPointerDown(handlePointer)
  // Ensure the complete modal is a direct child of <body> so fixed positioning
  // and high z-index won't be clipped by other containers or page layout.
  try {
    const complete = document.getElementById('completeModal')
    if (complete && complete.parentNode !== document.body) document.body.appendChild(complete)
  } catch (e) {}
  if (btnRestart) {
    btnRestart.addEventListener('click', function () {
      try {
        const hasProgress = (state.moves && state.moves > 0) || (state.score && state.score > 0) || (state.startTime != null)
        if (!hasProgress) { startNewGame(); return }
        showRestartConfirm()
      } catch (e) {}
    })
  }
  if (btnShowHighscores) { btnShowHighscores.addEventListener('click', function (e) { try { e && e.stopPropagation && e.stopPropagation(); if (settingsPanelGlobal) settingsPanelGlobal.style.display = 'none'; showCompleteModal({ readonly: true }); renderHighscores() } catch (err) {} }) }
  // update settings panel text on open
  try {
    const settingsDiffTxt = document.getElementById('settingsDiffTxt')
    const settingsThemeTxt = document.getElementById('settingsThemeTxt')
    const updateSettingsText = function () { const level = getCurrentLevel(); if (settingsDiffTxt) settingsDiffTxt.innerText = `Level ${currentLevelIndex + 1}: ${level.name} (${config.grid_size.rows}x${config.grid_size.cols})`; if (settingsThemeTxt) settingsThemeTxt.innerText = `Chủ đề: ${config.theme === 'animals' ? 'Động vật' : (config.theme === 'numbers' ? 'Số' : (config.theme === 'abstract' ? 'Trừu tượng' : config.theme))}` }
    if (btnSettingsGlobal) { btnSettingsGlobal.addEventListener('click', function () { try { updateSettingsText() } catch (e) {} }) }
    // also update when topbar selectors change
    const selT = document.getElementById('selTheme')
    if (selT) selT.addEventListener('change', function () { try { config.theme = selT.value; updateSettingsText() } catch (e) {} })
  } catch (e) {}
  // settings UI bindings (use cached elements)
  const selTheme = document.getElementById('selTheme')
  const btnApplySettings = document.getElementById('btnApplySettings')
  const btnCloseSettings = document.getElementById('btnCloseSettings')
  const inpPoints = document.getElementById('inpPoints')
  const inpPenalty = document.getElementById('inpPenalty')
  const inpTopN = document.getElementById('inpTopN')
  if (btnSettingsGlobal) { btnSettingsGlobal.addEventListener('click', function () { if (settingsPanelGlobal) { settingsPanelGlobal.style.display = (settingsPanelGlobal.style.display === 'block') ? 'none' : 'block' } }) }
  if (btnCloseSettings && settingsPanelGlobal) { btnCloseSettings.addEventListener('click', function () { settingsPanelGlobal.style.display = 'none' }) }
  if (btnApplySettings) {
    btnApplySettings.addEventListener('click', async function () {
      // theme
      if (selTheme) config.theme = selTheme.value || config.theme
      // scoring
      if (inpPoints) config.pointsPerMatch = Math.max(0, parseInt(inpPoints.value) || config.pointsPerMatch || 10)
      if (inpPenalty) config.penaltyPerMismatch = Math.max(0, parseInt(inpPenalty.value) || config.penaltyPerMismatch || 1)
      if (inpTopN) config.highscores_top = Math.max(1, parseInt(inpTopN.value) || config.highscores_top || 10)
      // player name and SFX
      if (inpPlayerName) { playerName = String(inpPlayerName.value || '').trim(); localStorage.setItem('lat-manh-ghep:playerName', playerName) }
      if (chkSfxEnable) config.sfxEnabled = !!chkSfxEnable.checked
      if (inpSfxVolume) { config.sfxVolume = Math.max(0, Math.min(1, parseFloat(inpSfxVolume.value) || 0.22)); if (sfxGain) sfxGain.gain.value = config.sfxVolume }
      // reload assets if theme changed then restart
      try { await loadAssets(function (loaded, total) { if (preloadBar) preloadBar.style.width = Math.round((loaded / total) * 100) + '%' }) } catch (e) { console.warn('loadAssets failed', e) }
      startNewGame(); if (settingsPanelGlobal) settingsPanelGlobal.style.display = 'none'
      // update settings text
      try { const sDiff = document.getElementById('settingsDiffTxt'); const sTheme = document.getElementById('settingsThemeTxt'); const level = getCurrentLevel(); if (sDiff) sDiff.innerText = `Level ${currentLevelIndex + 1}: ${level.name} (${config.grid_size.rows}x${config.grid_size.cols})`; if (sTheme) sTheme.innerText = `Chủ đề: ${config.theme === 'animals' ? 'Động vật' : (config.theme === 'numbers' ? 'Số' : config.theme)}` } catch (e) {}
    })
  }
  // set select defaults and inputs
  if (selTheme) selTheme.value = config.theme || 'animals'
  if (inpPoints) inpPoints.value = config.pointsPerMatch || 10
  if (inpPenalty) inpPenalty.value = config.penaltyPerMismatch || 1
  if (inpTopN) inpTopN.value = config.highscores_top || 10

  // apply changes from the topbar selects immediately
  try {
    if (selTheme) { selTheme.addEventListener('change', async function () { config.theme = selTheme.value || config.theme; try { if (preloader) preloader.style.display = 'flex'; await loadAssets(function (loaded, total) { if (preloadBar) preloadBar.style.width = Math.round((loaded / total) * 100) + '%' }) } catch (e) {} finally { if (preloader) preloader.style.display = 'none' } startNewGame() }) }
  } catch (e) {}

  // highscores difficulty buttons + theme selector - re-render table when changed
  // wire difficulty buttons
  try {
    setActiveHSDifficulty(levelKey())
    const btns = document.querySelectorAll('.hs-diff-btn')
    btns.forEach(b => { b.addEventListener('click', function () { const d = this.getAttribute('data-diff'); setActiveHSDifficulty(d); renderHighscores(d, getSelectedHSTheme()) }) })
  } catch (e) {}
  // wire highscores count selector
  try {
    const hsCountEl = document.getElementById('hsCountSelect')
    if (hsCountEl) { hsCountEl.value = (config.highscores_top || 10); hsCountEl.addEventListener('change', function () { renderHighscores(getSelectedHSDifficulty(), getSelectedHSTheme()) }) }
  } catch (e) {}
  // wire theme buttons
  try {
    setActiveHSTheme(config.theme || 'animals')
    const tbtns = document.querySelectorAll('.hs-theme-btn')
    tbtns.forEach(tb => { tb.addEventListener('click', function () { const th = this.getAttribute('data-theme'); setActiveHSTheme(th); renderHighscores(getSelectedHSDifficulty(), th) }) })
  } catch (e) {}

  // Resume audio on first user interaction (some browsers suspend AudioContext until user gesture)
  window.addEventListener('pointerdown', () => { try { if (typeof audioCtx !== 'undefined' && audioCtx && audioCtx.state === 'suspended') audioCtx.resume().catch(() => {}) } catch (e) {} }, { once: true })

  let last = performance.now()
  // reduce work when tab is not visible to save CPU/power
  document.addEventListener('visibilitychange', () => { if (!document.hidden) last = performance.now() })
  function loop (t) {
    if (document.hidden) { last = t; requestAnimationFrame(loop); return }
    const dt = t - last; last = t; update(dt); render(); requestAnimationFrame(loop)
  }
  // allow Escape key to close the completion modal and unlock input when pressed
  try {
    document.addEventListener('keydown', function (e) {
      try {
        if (e && (e.key === 'Escape' || e.key === 'Esc')) {
          const cm = document.getElementById('completeModal')
          if (cm) { hideModal(cm) } else { state.lock = false; pendingEntry = null; state.finished = false }
        }
      } catch (err) {}
    })
  } catch (e) {}
  requestAnimationFrame(loop)
}

async function loadAssets (progress) {
  // progress callback: (loaded, total, src)
  const frontPaths = []
  // prefer themed assets, but only load as many unique fronts as required by difficulty
  if (config.theme === 'animals') {
    const animals = ['cat', 'dog', 'fox', 'panda', 'owl', 'frog', 'lion', 'elephant', 'bear', 'rabbit']
    const requiredPairs = (config && config.grid_size) ? ((config.grid_size.rows * config.grid_size.cols) / 2) : 8
    // target only the number of unique fronts required (with a small sensible minimum)
    const targetCount = Math.min(36, Math.max(Math.ceil(requiredPairs), 8))
    // prefer theme-specific images first
    for (const a of animals) { frontPaths.push(`./src/assets/animals/${a}.svg`); if (frontPaths.length >= targetCount) break }
    // fill remaining slots with generic numbered fronts (if needed)
    if (frontPaths.length < targetCount) {
      for (let i = 1; i <= 36; i++) {
        const p = `./src/assets/front-${String(i).padStart(2, '0')}.svg`
        if (frontPaths.indexOf(p) === -1) frontPaths.push(p)
        if (frontPaths.length >= targetCount) break
      }
    }
  } else if (config.theme === 'numbers') {
    const requiredPairs = (config && config.grid_size) ? ((config.grid_size.rows * config.grid_size.cols) / 2) : 8
    const targetCount = Math.min(36, Math.max(Math.ceil(requiredPairs), 8))
    for (let i = 1; i <= 36; i++) {
      const p = `./src/assets/numbers/${String(i).padStart(2, '0')}.svg`
      frontPaths.push(p)
      if (frontPaths.length >= targetCount) break
    }
  } else if (config.theme === 'abstract') {
    const requiredPairs = (config && config.grid_size) ? ((config.grid_size.rows * config.grid_size.cols) / 2) : 8
    const targetCount = Math.min(36, Math.max(Math.ceil(requiredPairs), 8))
    for (let i = 1; i <= 36; i++) {
      const p = `./src/assets/abstract/${String(i).padStart(2, '0')}.svg`
      frontPaths.push(p)
      if (frontPaths.length >= targetCount) break
    }
  }
  // fallback to generic numbered fronts when no theme-specific set
  if (frontPaths.length === 0) { for (let i = 1; i <= 18; i++) frontPaths.push(`./src/assets/front-${String(i).padStart(2, '0')}.svg`) }
  const total = 1 + frontPaths.length
  // load back first
  try { assets.back = await loadImage('./src/assets/back.svg') } catch (e) { console.warn('fail load back', e); assets.back = null }
  if (progress) progress(1, total, 'back')
  // load fronts concurrently with limited concurrency
  // choose concurrency based on available CPU to avoid saturating low-end devices
  const hw = (typeof navigator !== 'undefined' && navigator.hardwareConcurrency) ? navigator.hardwareConcurrency : 4
  const concurrency = Math.max(2, Math.min(6, hw))
  const fronts = await loadImages(frontPaths, concurrency, function (done, totalFronts, src) { if (progress) try { progress(1 + done, total, src) } catch (e) {} })
  // filter out failed loads
  const filtered = (fronts || []).filter(x => x)
  assets.fronts = filtered.length ? filtered : (assets.back ? [assets.back] : [])
}

function highscoresKey (dOverride, tOverride) { const sz = dOverride || levelKey(); const themeName = tOverride || (config.theme || 'default'); return `lat-manh-ghep:highscores:${sz}:${themeName}` }

function highscoresFullKey (dOverride, tOverride) { return highscoresKey(dOverride, tOverride) + ':all' }

function loadHighscores (dOverride, tOverride, full = false) {
  try {
    const key = full ? highscoresFullKey(dOverride, tOverride) : highscoresKey(dOverride, tOverride)
    const raw = localStorage.getItem(key)
    return raw ? JSON.parse(raw) : []
  } catch (e) { return [] }
}

function saveHighscore (entry) {
  if (!entry) return
  // maintain a full list and a trimmed top-N list for quick reads
  try {
    const fullKey = highscoresFullKey()
    const mainKey = highscoresKey()
    const rawFull = localStorage.getItem(fullKey)
    const listFull = rawFull ? JSON.parse(rawFull) : loadHighscores()
    listFull.push(entry)
    // sort full list
    listFull.sort((a, b) => { if (a.moves !== b.moves) return a.moves - b.moves; if (a.time !== b.time) return a.time - b.time; return (b.score || 0) - (a.score || 0) })
    // persist full list
    localStorage.setItem(fullKey, JSON.stringify(listFull))
    // also store trimmed top N per config for legacy reads
    const top = (config.highscores_top && Number.isFinite(config.highscores_top)) ? config.highscores_top : 10
    const trimmed = listFull.slice(0, Math.max(1, top))
    localStorage.setItem(mainKey, JSON.stringify(trimmed))
    // attempt to POST to server (non-blocking)
    try { postHighscoreToServer(entry).then(ok => { if (ok) showInlineNotice(document.getElementById('completeModal') || document.body, 'Điểm đã lưu lên server'); else showInlineNotice(document.getElementById('completeModal') || document.body, 'Lưu trên máy (offline)') }).catch(() => {}) } catch (e) {}
  } catch (e) { console.warn('saveHighscore failed', e) }
}

async function postHighscoreToServer (entry) {
  try {
    if (!config || !config.highscoresApi) return false
    // Avoid noisy cross-origin errors in dev if the backend isn't running.
    // Only POST when the configured API is same-origin with the current page.
    const apiUrl = new URL(config.highscoresApi, window.location.origin)
    if (apiUrl.origin !== window.location.origin) return false
    const res = await fetch(apiUrl.toString(), { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(entry) })
    return res && res.ok
  } catch (e) { return false }
}

async function fetchHighscoresFromServer (diff, theme, limit) {
  try {
    if (!config || !config.highscoresApi) return null
    // Only attempt server fetch when highscoresApi is same-origin to avoid
    // noisy network errors when a backend on another port isn't running.
    const apiUrl = new URL(config.highscoresApi, window.location.origin)
    if (apiUrl.origin !== window.location.origin) return null
    const url = new URL(apiUrl.toString())
    if (diff) url.searchParams.set('difficulty', diff)
    if (theme) url.searchParams.set('theme', theme)
    if (limit) url.searchParams.set('limit', String(limit))
    const res = await fetch(url.toString(), { cache: 'no-store' })
    if (!res.ok) return null
    const data = await res.json()
    if (Array.isArray(data)) return data
    return null
  } catch (e) { return null }
}

// buildAtlas moved to src/engine/atlas.js and re-exported from src/engine/index.js

function showToast (msg, timeout = 1800) { try { const t = document.createElement('div'); t.style.position = 'fixed'; t.style.left = '50%'; t.style.top = '12px'; t.style.transform = 'translateX(-50%)'; t.style.background = 'rgba(8,16,24,0.9)'; t.style.padding = '8px 14px'; t.style.borderRadius = '8px'; t.style.color = '#eaf2ff'; t.style.zIndex = 99999; t.style.boxShadow = '0 8px 30px rgba(0,0,0,0.6)'; t.innerText = msg; document.body.appendChild(t); setTimeout(() => { t.style.transition = 'opacity .18s'; t.style.opacity = '0'; setTimeout(() => t.remove(), 220) }, timeout) } catch (e) {} }

function exportHighscores (dOverride, tOverride) {
  const list = loadHighscores(dOverride, tOverride, true) || loadHighscores(dOverride, tOverride, false)
  const blob = new Blob([JSON.stringify(list, null, 2)], { type: 'application/json' })
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = `lat-manh-ghep-highscores-${highscoresKey(dOverride, tOverride)}.json`
  document.body.appendChild(a)
  a.click()
  a.remove()
  URL.revokeObjectURL(url)
}
function importHighscoresFromFile (file, dOverride, tOverride) { const reader = new FileReader(); reader.onload = e => { try { const data = JSON.parse(e.target.result); if (Array.isArray(data)) { try { localStorage.setItem(highscoresFullKey(dOverride, tOverride), JSON.stringify(data)) } catch (err) {} localStorage.setItem(highscoresKey(dOverride, tOverride), JSON.stringify((data || []).slice(0, (config.highscores_top || 10)))); showInlineNotice(document.getElementById('completeModal'), 'Nhập bảng xếp hạng thành công.') } else showInlineNotice(document.getElementById('completeModal'), 'File không hợp lệ') } catch (err) { showInlineNotice(document.getElementById('completeModal'), 'Không đọc được file') } renderHighscores(dOverride, tOverride) }; reader.readAsText(file) }
function resetHighscores (dOverride, tOverride) { if (!confirm('Xoá bảng xếp hạng cho chế độ này?')) return; localStorage.removeItem(highscoresKey(dOverride, tOverride)); try { localStorage.removeItem(highscoresFullKey(dOverride, tOverride)) } catch (e) {} renderHighscores(dOverride, tOverride) }

function showInlineNotice (overlayOrId, msg) { const overlay = (typeof overlayOrId === 'string') ? document.getElementById(overlayOrId) : overlayOrId; if (!overlay) return; const content = overlay.querySelector('.modal'); if (!content) return; const existing = content.querySelector('.modal-notice'); if (existing) existing.remove(); const n = document.createElement('div'); n.className = 'modal-notice'; n.innerText = msg; const h2 = content.querySelector('h2'); h2.parentNode.insertBefore(n, h2.nextSibling); setTimeout(() => { if (n && n.parentNode) n.parentNode.removeChild(n) }, 2200) }

function showSaveConfirm (entry) {
  try {
    const modal = document.getElementById('saveConfirmModal')
    const txt = document.getElementById('saveConfirmText')
    if (!modal || !txt) return
    const saved = entry || { score: state.score, moves: state.moves, time: Math.round(state.elapsed), date: Date.now() }
    const savedTime = new Date(saved.date || Date.now())
    txt.innerText = `Bạn vừa lưu trò chơi với số điểm ${saved.score || 0} • Thời gian: ${formatTime(saved.time || 0)} • Lượt mở thẻ: ${saved.moves || 0} • Thời gian lưu điểm: ${savedTime.toLocaleString()}.\nBạn có muốn tiếp tục hay về trang chủ?`
    // hide any other overlays immediately to avoid blocking
    try { hideAllModalsExcept('saveConfirmModal') } catch (e) {}
    // show modal
    modal.style.display = 'flex'
    requestAnimationFrame(() => modal.classList.add('show'))
    // cleanup stale handlers, then attach handlers for buttons and track them for cleanup
    if (modal._handlers) { try { modal._handlers.forEach(h => { try { h.el.removeEventListener(h.type, h.fn) } catch (e) {} }) } catch (e) {} }
    modal._handlers = []
    const btnRet = document.getElementById('btnReturnHome')
    const btnCont = document.getElementById('btnResumeSaved')
    const onReturn = function () { try { window.location.href = '/' } catch (e) {} }
    const onContinue = function () { try { hideModal(modal); startNewGame() } catch (e) {} }
    if (btnRet) { btnRet.addEventListener('click', onReturn); modal._handlers.push({ el: btnRet, type: 'click', fn: onReturn }) }
    if (btnCont) { btnCont.addEventListener('click', onContinue); modal._handlers.push({ el: btnCont, type: 'click', fn: onContinue }) }
  } catch (e) { console.warn('showSaveConfirm failed', e) }
}

function showRestartConfirm () {
  try {
    const modal = document.getElementById('restartConfirmModal')
    const txt = document.getElementById('restartConfirmText')
    if (!modal || !txt) return
    const score = state.score || 0
    const moves = state.moves || 0
    txt.innerText = `Bạn có chắc muốn huỷ bỏ tiến trình hiện tại và xóa số điểm (Điểm: ${score} • Lượt: ${moves})? Hành động này không thể hoàn tác.`
    try { hideAllModalsExcept('restartConfirmModal') } catch (e) {}
    modal.style.display = 'flex'
    requestAnimationFrame(() => modal.classList.add('show'))
    // cleanup stale handlers
    if (modal._handlers) { try { modal._handlers.forEach(h => { try { h.el.removeEventListener(h.type, h.fn) } catch (e) {} }) } catch (e) {} }
    modal._handlers = []
    const btnCancel = document.getElementById('btnCancelRestart')
    const btnConfirm = document.getElementById('btnConfirmRestart')
    const onCancel = function () { try { hideModal(modal) } catch (e) {} }
    const onConfirm = function () { try { hideModal(modal); pendingEntry = null; state.score = 0; state.moves = 0; state.startTime = null; state.elapsed = 0; state.first = state.second = null; state.lock = false; state.matchedPairs = 0; startNewGame(); showToast('Đã huỷ và khởi động lại') } catch (e) {} }
    if (btnCancel) { btnCancel.addEventListener('click', onCancel); modal._handlers.push({ el: btnCancel, type: 'click', fn: onCancel }) }
    if (btnConfirm) { btnConfirm.addEventListener('click', onConfirm); modal._handlers.push({ el: btnConfirm, type: 'click', fn: onConfirm }) }
  } catch (e) { console.warn('showRestartConfirm failed', e) }
}

function hideAllModalsExcept (exceptId) {
  try {
    const overlays = document.querySelectorAll('.modal-overlay')
    overlays.forEach(o => {
      try {
        if (!o || !o.id) return
        // always clear any pending hide timers to avoid a stale timer hiding a modal later
        if (o._hideTimer) { clearTimeout(o._hideTimer); o._hideTimer = null }
        if (o.id === exceptId) return
        o.classList.remove('show')
        // remove handlers quickly
        const handlers = o._handlers || []
        handlers.forEach(h => { try { h.el.removeEventListener(h.type, h.fn) } catch (e) {} })
        o._handlers = []
        o.style.display = 'none'
      } catch (e) {}
    })
  } catch (e) {}
}

// Render highscores as a table with columns: Rank, Name, Điểm, Thời gian, Lượt mở thẻ, Thời gian lưu điểm
async function renderHighscores (selectedDifficulty, selectedTheme) {
  const hsEl = document.getElementById('highscores'); if (!hsEl) return
  const diff = selectedDifficulty || getSelectedHSDifficulty() || levelKey()
  const theme = selectedTheme || getSelectedHSTheme() || (config.theme || 'default')
  // number of rows to display (read from UI if present)
  const hsCountEl = document.getElementById('hsCountSelect')
  const showCount = hsCountEl ? parseInt(hsCountEl.value || String(config.highscores_top || 10), 10) : null
  // try to fetch from server if available, fallback to localStorage
  let list = []
  try {
    if (config && config.highscoresApi) {
      const serverList = await fetchHighscoresFromServer(diff, theme, showCount || config.highscores_top || 10)
      if (Array.isArray(serverList) && serverList.length) { list = serverList }
    }
  } catch (e) {}
  // if server didn't return, fallback to client storage logic
  if (!list || !list.length) {
    try {
      const trimmed = loadHighscores(diff, theme, false) || []
      if (showCount && Number.isFinite(showCount) && showCount > (trimmed.length || 0)) {
        const full = loadHighscores(diff, theme, true) || []
        list = full.length ? full : trimmed
      } else {
        list = trimmed
      }
    } catch (e) { list = [] }
  }
  if (!list || !list.length) { hsEl.innerHTML = '<div style="padding:8px;color:#aaa">Chưa có bảng xếp hạng.</div>'; return }
  // limit number of displayed rows
  if (showCount && Number.isFinite(showCount)) list = list.slice(0, Math.max(1, showCount))
  // build table
  const table = document.createElement('div'); table.style.display = 'grid'; table.style.gridTemplateColumns = '48px 1fr 80px 90px 90px 160px'; table.style.gap = '8px'; table.style.alignItems = 'center'; table.style.padding = '8px'
  // header
  const headers = ['#', 'Tên', 'Điểm', 'Thời gian', 'Lượt mở thẻ', 'Thời gian lưu điểm']
  headers.forEach(h => { const hh = document.createElement('div'); hh.style.fontWeight = '700'; hh.style.color = '#9fb3bd'; hh.style.fontSize = '13px'; hh.innerText = h; table.appendChild(hh) })
  // rows
  list.forEach((h, i) => {
    const rank = document.createElement('div'); rank.style.color = '#a8d0e6'; rank.style.fontWeight = '700'; rank.innerText = `#${i + 1}`; table.appendChild(rank)
    const name = document.createElement('div'); name.style.fontWeight = '600'; name.innerText = h.name || 'Người chơi'; table.appendChild(name)
    const score = document.createElement('div'); score.style.textAlign = 'left'; score.innerText = String(h.score || 0); table.appendChild(score)
    const time = document.createElement('div'); time.innerText = formatTime(h.time || 0); table.appendChild(time)
    const moves = document.createElement('div'); moves.innerText = String(h.moves || 0); table.appendChild(moves)
    const date = document.createElement('div'); date.style.color = '#9fb3bd'; date.innerText = new Date(h.date).toLocaleString(); table.appendChild(date)
  })
  hsEl.innerHTML = ''; hsEl.appendChild(table)
}

function hideModal (modal) {
  if (!modal) return // remove show class then hide after transition
  // Disconnect stale modal observers from older sessions if they exist.
  try {
    if (modal._enforce) { try { if (modal._enforce.mo) modal._enforce.mo.disconnect() } catch (e) {} try { if (modal._enforce.bodyMo) modal._enforce.bodyMo.disconnect() } catch (e) {} try { if (modal._enforce.cleanupTimer) clearTimeout(modal._enforce.cleanupTimer) } catch (e) {} modal._enforce = null }
  } catch (e) {}
  // Remove any globally-injected force-style that may keep the modal visible via !important rules.
  try { const forceSt = document.getElementById('latm-modal-force-style'); if (forceSt && forceSt.parentNode) { forceSt.parentNode.removeChild(forceSt) } } catch (e) {}
  // remove visible class to start CSS hide transition
  modal.classList.remove('show')
  // if this is the completion modal, hide it immediately to avoid overlaying the next level game screen
  try { if (modal.id === 'completeModal') { modal.style.display = 'none'; modal.style.pointerEvents = ''; modal.style.opacity = ''; modal.style.visibility = ''; const inner = modal.querySelector && modal.querySelector('.modal'); if (inner) { inner.style.opacity = ''; inner.style.transform = ''; inner.style.zIndex = '' } } } catch (e) {}
  // restore focus to previously focused element if available
  try { if (modal._previousActiveElement && typeof modal._previousActiveElement.focus === 'function') { try { modal._previousActiveElement.focus() } catch (e) {} } modal._previousActiveElement = null } catch (e) {}
  // If this was the completion modal, make sure the game isn't left locked.
  // Preserve the finished state so the game does not immediately re-finalize
  // when the completion board is closed without restarting.
  try {
    if (modal.id === 'completeModal') {
      try { state.lock = false } catch (e) {}
      try { pendingEntry = null } catch (e) {}
    }
  } catch (e) {}
  // cleanup handlers attached during show
  const handlers = modal._handlers || []; handlers.forEach(h => { try { h.el.removeEventListener(h.type, h.fn) } catch (e) {} }); modal._handlers = []
  // if there's an existing hide timer, clear it before scheduling a new one
  try { if (modal._hideTimer) { clearTimeout(modal._hideTimer); modal._hideTimer = null } } catch (e) {}
  // also remove any aggressive inline styles applied by enforcement so hiding is immediate
  try { modal.style.pointerEvents = ''; modal.style.zIndex = ''; modal.style.visibility = ''; modal.style.opacity = ''; const inner = modal.querySelector && modal.querySelector('.modal'); if (inner) { inner.style.opacity = ''; inner.style.transform = ''; inner.style.zIndex = '' } } catch (e) {}
  // schedule the final display:none after transition completes
  // clear any auto-unlock watchdog if present
  try { if (modal._autoUnlockTimer) { clearTimeout(modal._autoUnlockTimer); modal._autoUnlockTimer = null } } catch (e) {}
  modal._hideTimer = setTimeout(() => { try { modal.style.display = 'none' } catch (e) {} modal._hideTimer = null }, 260)
}

function showCompleteModal (options) {
  // options: { readonly: boolean }
  const opts = options || {}
  const readonly = !!opts.readonly
  const force = !!opts.force
  // Defensive: only show completion modal when game is finished or when explicitly forced/read-only (or autotest)
  try {
    const isAutoTest = (typeof location !== 'undefined' && String(location.search || '').indexOf('autotest=1') !== -1)
    if (!force) { if (!state.finished && !readonly && !isAutoTest) { try { console.warn('showCompleteModal suppressed: game not finished', { finished: state.finished }) } catch (e) {} return } }
  } catch (e) {}
  let modal = document.getElementById('completeModal')
  if (!modal) {
    try {
      console.warn('showCompleteModal: completeModal not found, injecting minimal fallback modal into DOM')
      modal = document.createElement('div')
      modal.id = 'completeModal'
      modal.className = 'modal-overlay'
      modal.style.display = 'flex'
      modal.innerHTML = '<div class="modal"><h2>Chúc mừng - Hoàn thành màn chơi</h2><div id="completeSummary" style="margin-bottom:8px">Lượt: 0 • Thời gian: 0:00 • Điểm: 0</div><div id="highscores" class="hs-list"></div><div style="margin-top:12px;display:flex;gap:8px;justify-content:flex-end"><button id="btnStopSave">Dừng & lưu</button><button id="btnPlayAgain">Chơi lại</button><button id="btnCloseModal">Đóng</button></div></div>'
      document.body.appendChild(modal)
    } catch (e) { console.warn('showCompleteModal: fallback injection failed', e) }
  }
  const summary = document.getElementById('completeSummary')
  if (!readonly && summary) summary.innerText = `Level ${currentLevelIndex + 1} • Lượt: ${state.moves} • Thời gian: ${formatTime(state.elapsed)} • Điểm: ${state.score}`
  const nameInput = document.getElementById('completePlayerName'); if (nameInput) nameInput.value = playerName || ''
  // ensure the level button reflects the current game level then render highscores
  try { setActiveHSDifficulty(levelKey()); setActiveHSTheme(config.theme || 'animals') } catch (e) {}
  renderHighscores(getSelectedHSDifficulty(), getSelectedHSTheme())
  // adjust UI for readonly view (highscores-only)
  const h2 = modal.querySelector('.modal h2')
  const btnStopSave = document.getElementById('btnStopSave')
  const inputFile = document.getElementById('hsImportFile')
  const btnExport = document.getElementById('btnExportHS')
  if (readonly) {
    if (h2) h2.innerText = 'Bảng xếp hạng'
    if (summary) summary.style.display = 'none'
    if (nameInput) nameInput.style.display = 'none'
    if (btnStopSave) btnStopSave.style.display = 'none'
    if (inputFile) inputFile.style.display = 'none'
    if (btnExport) btnExport.style.display = 'none'
  } else {
    if (h2) h2.innerText = 'Chúc mừng - Hoàn thành màn chơi'
    if (summary) summary.style.display = ''
    if (nameInput) nameInput.style.display = ''
    if (btnStopSave) btnStopSave.style.display = ''
    if (inputFile) inputFile.style.display = ''
    if (btnExport) btnExport.style.display = ''
  }

  // show overlay with animation
  // if a previous hide timer is pending, cancel it so the modal won't be hidden unexpectedly
  try { if (modal._hideTimer) { clearTimeout(modal._hideTimer); modal._hideTimer = null } } catch (e) {}
  // ensure other overlays aren't blocking
  try { hideAllModalsExcept('completeModal') } catch (e) {}
  modal.style.display = 'flex'
  // small defer to allow CSS transition
  requestAnimationFrame(() => { modal.classList.add('show') })
  // focus management: save previous focus and move focus into modal
  try {
    modal._previousActiveElement = document.activeElement
    setTimeout(() => {
      try {
        const focusTarget = modal.querySelector('button, [href], input, select, textarea, [tabindex]:not([tabindex="-1"])')
        if (focusTarget && typeof focusTarget.focus === 'function') focusTarget.focus()
      } catch (e) {}
    }, 60)
  } catch (e) {}
  // in some edge cases the modal may be shown while layout/animations are still running - ensure it becomes visible
  setTimeout(() => { try { modal.classList.add('show'); modal.style.display = 'flex' } catch (e) {} }, 120)
  // attach handlers (collected for cleanup)
  // cleanup any stale handlers from previous opens, then prepare container
  if (modal._handlers) { try { modal._handlers.forEach(h => { try { h.el.removeEventListener(h.type, h.fn) } catch (e) {} }) } catch (e) {} }
  modal._handlers = []

  // backdrop click: close when clicking outside modal content
  try {
    const onOverlayClick = function (ev) { try { const inner = modal.querySelector && modal.querySelector('.modal'); if (ev.target === modal || (inner && !inner.contains(ev.target))) { try { hideModal(modal) } catch (e) {} } } catch (e) {} }
    modal.addEventListener('click', onOverlayClick)
    modal._handlers.push({ el: modal, type: 'click', fn: onOverlayClick })
  } catch (e) {}

  // player name inline edit in header - ensure visibility on open and cancel on outside click
  try {
    const hsName = document.getElementById('hsPlayerName')
    const hsEdit = document.getElementById('hsPlayerEdit')
    const hsSave = document.getElementById('hsPlayerSave')
    if (hsName) { hsName.innerText = playerName || 'Người chơi'; hsName.style.display = 'inline-block' }
    if (hsEdit) hsEdit.style.display = 'none'
    if (hsSave) hsSave.style.display = 'none'
    if (hsName && hsEdit && hsSave) {
      let onDocClick = null
      const onNameClick = function () {
        hsEdit.value = playerName || ''
        hsName.style.display = 'none'
        hsEdit.style.display = 'inline-block'
        hsSave.style.display = 'inline-block'
        try { hsEdit.focus(); hsEdit.select() } catch (e) {}
        // add outside-click listener to cancel edit when clicking anywhere except the edit controls
        onDocClick = function (ev) {
          try {
            const t = ev.target
            if (t === hsEdit || t === hsSave || hsEdit.contains(t) || hsSave.contains(t)) return
            // cancel edit without saving
            hsEdit.style.display = 'none'
            hsSave.style.display = 'none'
            hsName.style.display = 'inline-block'
            document.removeEventListener('click', onDocClick)
            if (modal._handlers) { for (let i = modal._handlers.length - 1; i >= 0; i--) { const h = modal._handlers[i]; if (h.el === document && h.type === 'click' && h.fn === onDocClick) { modal._handlers.splice(i, 1); break } } }
          } catch (err) {}
        }
        document.addEventListener('click', onDocClick)
        modal._handlers.push({ el: document, type: 'click', fn: onDocClick })
      }
      const onSaveName = function () {
        const nv = (hsEdit.value || '').trim() || 'Người chơi'
        playerName = nv
        localStorage.setItem('lat-manh-ghep:playerName', playerName)
        hsName.innerText = playerName
        hsEdit.style.display = 'none'
        hsSave.style.display = 'none'
        hsName.style.display = 'inline-block'
        renderHighscores(getSelectedHSDifficulty(), getSelectedHSTheme())
        showInlineNotice(modal, 'Tên đã được lưu.')
        if (onDocClick) { try { document.removeEventListener('click', onDocClick) } catch (e) {} }
        if (modal._handlers) { for (let i = modal._handlers.length - 1; i >= 0; i--) { const h = modal._handlers[i]; if (h.el === document && h.type === 'click' && h.fn === onDocClick) { modal._handlers.splice(i, 1); break } } }
      }
      const onKey = function (e) { if (e && (e.key === 'Enter' || e.keyCode === 13)) { onSaveName() } }
      hsName.addEventListener('click', onNameClick); modal._handlers.push({ el: hsName, type: 'click', fn: onNameClick })
      hsSave.addEventListener('click', onSaveName); modal._handlers.push({ el: hsSave, type: 'click', fn: onSaveName })
      hsEdit.addEventListener('keydown', onKey); modal._handlers.push({ el: hsEdit, type: 'keydown', fn: onKey })
    }
  } catch (e) {}
  // determine if a next level is available in the progressive flow
  const btnNext = document.getElementById('btnNextLevel')
  if (btnNext) {
    try {
      if (!readonly && currentLevelIndex < LEVEL_FLOW.length - 1) {
        btnNext.style.display = ''
        btnNext.textContent = `Level ${currentLevelIndex + 2}`
      } else {
        btnNext.style.display = 'none'
      }
    } catch (e) { if (btnNext) btnNext.style.display = 'none' }
  }
  // Stop & Save button (only when not readonly)
  if (!readonly) {
    if (btnStopSave) {
      const onStopSave = () => {
        const n = (document.getElementById('completePlayerName')?.value || '').trim() || playerName || 'Người chơi'
        playerName = n; localStorage.setItem('lat-manh-ghep:playerName', playerName)
        let savedEntry = null
        if (pendingEntry) {
          pendingEntry.name = playerName
          saveHighscore(pendingEntry)
          savedEntry = Object.assign({}, pendingEntry)
          pendingEntry = null
        }
        renderHighscores(getSelectedHSDifficulty(), getSelectedHSTheme())
        showInlineNotice(modal, 'Điểm đã được lưu.')
        hideModal(modal)
        // show confirmation offering to return home or restart this level
        showSaveConfirm(savedEntry)
      }
      btnStopSave.addEventListener('click', onStopSave)
      modal._handlers.push({ el: btnStopSave, type: 'click', fn: onStopSave })
    }
  }
  // optional local file import/export controls
  if (!readonly) { if (inputFile) { const onChange = function (e) { const f = inputFile.files && inputFile.files[0]; if (f) importHighscoresFromFile(f); inputFile.value = '' }; inputFile.addEventListener('change', onChange); modal._handlers.push({ el: inputFile, type: 'change', fn: onChange }) } }
  if (!readonly) { if (btnExport) { const onExp = () => exportHighscores(); btnExport.addEventListener('click', onExp); modal._handlers.push({ el: btnExport, type: 'click', fn: onExp }) } }
  const btnReset = document.getElementById('btnResetHS'); if (btnReset) { const onReset = () => { resetHighscores(); renderHighscores() }; btnReset.addEventListener('click', onReset); modal._handlers.push({ el: btnReset, type: 'click', fn: onReset }) }
  if (!readonly) { const btnExp = document.getElementById('btnExportHS'); const inpFile = document.getElementById('hsImportFile'); const btnR = document.getElementById('btnResetHS'); if (btnExp) { const onExp2 = () => { const sd = getSelectedHSDifficulty(); const st = getSelectedHSTheme(); exportHighscores(sd, st) }; btnExp.addEventListener('click', onExp2); modal._handlers.push({ el: btnExp, type: 'click', fn: onExp2 }) } if (inpFile) { const onImp2 = function (e) { const f = inpFile.files && inpFile.files[0]; if (f) { const sd = getSelectedHSDifficulty(); const st = getSelectedHSTheme(); importHighscoresFromFile(f, sd, st) } inpFile.value = '' }; inpFile.addEventListener('change', onImp2); modal._handlers.push({ el: inpFile, type: 'change', fn: onImp2 }) } if (btnR) { const onR2 = () => { const sd = getSelectedHSDifficulty(); const st = getSelectedHSTheme(); resetHighscores(sd, st) }; btnR.addEventListener('click', onR2); modal._handlers.push({ el: btnR, type: 'click', fn: onR2 }) } }
  const btnPlay = document.getElementById('btnPlayAgain'); if (btnPlay) { const onPlay = () => { hideModal(modal); state.finished = false; state.score = 0; pendingEntry = null; startNewGame() }; btnPlay.addEventListener('click', onPlay); modal._handlers.push({ el: btnPlay, type: 'click', fn: onPlay }) }
  // next level handler
  if (btnNext) {
    const onNext = async () => {
      if (currentLevelIndex >= LEVEL_FLOW.length - 1) return
      btnNext.disabled = true
      applyLevelPreset(currentLevelIndex + 1)
      hideModal(modal)
      pendingEntry = null
      try {
        if (preloader) preloader.style.display = 'flex'
        await loadAssets(function (loaded, total) { if (preloadBar) preloadBar.style.width = Math.round((loaded / total) * 100) + '%' })
      } catch (e) {
        console.warn('loadAssets failed for next level', e)
      } finally {
        if (preloader) preloader.style.display = 'none'
      }
      startNewGame()
      state.lock = false
      btnNext.disabled = false
      showToast(`Level ${currentLevelIndex + 1}`)
    }; btnNext.addEventListener('click', onNext); modal._handlers.push({ el: btnNext, type: 'click', fn: onNext })
  }
  const btnClose = document.getElementById('btnCloseModal'); if (btnClose) {
    const onClose = () => { // auto-save anonymous if entry pending
      if (!readonly && pendingEntry) { pendingEntry.name = playerName || 'Người chơi'; saveHighscore(pendingEntry); pendingEntry = null }
      hideModal(modal)
    }; btnClose.addEventListener('click', onClose); modal._handlers.push({ el: btnClose, type: 'click', fn: onClose })
  }
}

function finalizeGame () {
  const hasStarted = state.startTime != null || state.moves > 0 || state.matchedPairs > 0
  if (!hasStarted) { try { console.warn('finalizeGame suppressed: game has not started yet', { state }) } catch (e) {} return }
  // Defensive: ensure `totalPairs` is sane. If it's invalid, attempt to
  // recover it from the current `config.grid_size` (or fall back to 4x4).
  if (!Number.isFinite(state.totalPairs) || state.totalPairs <= 0) {
    try {
      const r = (config && config.grid_size && Number(config.grid_size.rows)) ? Number(config.grid_size.rows) : 4
      const c = (config && config.grid_size && Number(config.grid_size.cols)) ? Number(config.grid_size.cols) : 4
      const recovered = Math.max(1, Math.floor((r * c) / 2))
      state.totalPairs = recovered
      console.warn('finalizeGame: recovered invalid totalPairs ->', state.totalPairs, { cfgRows: r, cfgCols: c })
    } catch (err) { try { console.warn('finalizeGame aborted: invalid totalPairs', state.totalPairs) } catch (e) {} return }
    if (!Number.isFinite(state.totalPairs) || state.totalPairs <= 0) { try { console.warn('finalizeGame aborted after fallback: invalid totalPairs', state.totalPairs) } catch (e) {} return }
  }
  if (state.finished) return
  state.finished = true
  pendingEntry = { score: state.score, moves: state.moves, time: Math.round(state.elapsed), date: Date.now(), level: currentLevelIndex + 1, levelName: getCurrentLevel().name }
  try { showCompleteModal() } catch (e) { console.error('showCompleteModal failed', e && e.message ? e.message : e) }
  // If modal didn't appear due to a DOM issue or race, ensure it is visible once.
  try {
    const modal = document.getElementById('completeModal')
    if (modal) {
      try {
        // Ensure modal is last in document flow so it is above other elements
        if (modal.parentNode !== document.body) document.body.appendChild(modal)
      } catch (e) {}
      try {
        modal.style.position = 'fixed'
        modal.style.left = '0'; modal.style.top = '0'; modal.style.right = '0'; modal.style.bottom = '0'
        modal.style.display = 'flex'
        modal.style.pointerEvents = 'auto'
        modal.style.zIndex = '10005'
        const inner = modal.querySelector('.modal')
        if (inner) { inner.style.opacity = '1'; inner.style.transform = 'translateY(0) scale(1)'; try { inner.style.zIndex = String(Number(modal.style.zIndex) + 1) } catch (e) {} }
        modal.classList && modal.classList.add('show')
      } catch (err) { console.warn('finalizeGame: failed to enforce modal visibility', err) }
    } else {
      console.warn('finalizeGame: completeModal element not found in DOM; injecting fallback now')
      try {
        const fallback = document.createElement('div')
        fallback.id = 'completeModal'; fallback.className = 'modal-overlay'
        fallback.style.position = 'fixed'; fallback.style.left = '0'; fallback.style.top = '0'; fallback.style.right = '0'; fallback.style.bottom = '0'
        fallback.style.display = 'flex'; fallback.style.zIndex = '10005'
        fallback.innerHTML = '<div class="modal"><h2>Chúc mừng - Hoàn thành</h2><div id="completeSummary">Lượt: ' + state.moves + ' • Thời gian: ' + formatTime(state.elapsed) + ' • Điểm: ' + state.score + '</div><div style="margin-top:12px"><button id="btnCloseModal">Đóng</button></div></div>'
        document.body.appendChild(fallback)
        const btnClose = document.getElementById('btnCloseModal'); if (btnClose) { btnClose.addEventListener('click', () => { try { hideModal(fallback) } catch (e) {} }) }
      } catch (e) { console.warn('finalizeGame: failed to inject fallback modal', e) }
    }
  } catch (err) { console.warn('finalizeGame fallback check failed', err) }
}

function startNewGame () {
  ecs._next = 1; for (const m of ecs.components.values()) m.clear()
  entities.length = 0; spriteCache.clear()
  // ensure any open modal overlays are closed when starting a new game
  try {
    const overlays = document.querySelectorAll('.modal-overlay')
    overlays.forEach(o => {
      try {
        if (o._hideTimer) { clearTimeout(o._hideTimer); o._hideTimer = null }
        o.classList.remove('show')
        o.style.display = 'none'
        const handlers = o._handlers || []
        handlers.forEach(h => { try { h.el.removeEventListener(h.type, h.fn) } catch (e) {} })
        o._handlers = []
      } catch (e) {}
    })
  } catch (e) {}
  // Reset runtime flags including the finished marker so subsequent games can complete
  state.finished = false
  state.first = state.second = null; state.lock = false; state.moves = 0; state.startTime = null; state.elapsed = 0; state.matchedPairs = 0; state.comparing = false; state.pendingUnflipUntil = null; state.score = 0
  const rows = config.grid_size.rows; const cols = config.grid_size.cols; const total = rows * cols; state.totalPairs = total / 2
  updateLevelUI()
  try { if (window.__latm && typeof window.__latm.__log === 'function') { window.__latm.__log('startNewGame', { rows, cols, totalPairs: state.totalPairs, fronts: (assets.fronts || []).length }) } } catch (e) {}
  const ids = []
  for (let i = 0; i < state.totalPairs; i++) { ids.push(i); ids.push(i) }
  shuffle(ids)
  // decide whether to cache horizontally-flipped fronts once (helps low-end devices)
  try {
    const lowEnd = ((navigator.hardwareConcurrency && navigator.hardwareConcurrency <= 2) || (navigator.deviceMemory && navigator.deviceMemory <= 1))
    rotateCacheEnabled = (config.theme === 'numbers') && ((config.rotateCache === true) || lowEnd)
  } catch (e) { rotateCacheEnabled = false }
  // adaptive spacing: compute tile sizes from visible canvas area and topbar so mobile/tablet fit nicely
  // reduce default padding/gap so tiles can expand closer to canvas edges
  const baseGap = 12; const basePadding = 12
  const scale = (scaler && typeof scaler.scale === 'number') ? scaler.scale : 1
  // measure canvas area on screen (use bounding rect so CSS and responsive layouts are respected)
  const canvasRect = (canvas && canvas.getBoundingClientRect) ? canvas.getBoundingClientRect() : null
  const canvasDisplayW = canvasRect ? canvasRect.width : (GAME_W * scale)
  const canvasDisplayH = canvasRect ? canvasRect.height : (GAME_H * scale)
  // measure how much of the topbar actually overlays the canvas (in CSS pixels)
  const topbarEl = document.querySelector('.topbar')
  const topbarRect = (topbarEl && topbarEl.getBoundingClientRect) ? topbarEl.getBoundingClientRect() : { top: 0, bottom: 0, height: 0 }
  const topbarOverlap = canvasRect && topbarRect ? Math.max(0, Math.min(topbarRect.bottom, canvasRect.bottom) - Math.max(topbarRect.top, canvasRect.top)) : 0
  const topbarVisualH = Math.round(topbarOverlap)
  // visual padding/gap scaled down for small screens
  let paddingVisual = Math.max(8, Math.round(basePadding * Math.min(1, scale)))
  let gapVisual = Math.max(4, Math.round(baseGap * Math.min(1, scale)))
  // on narrow screens, minimize padding/gap so tiles touch nearer to edges
  if (canvasDisplayW <= 420) {
    // keep tiny margins for UI readability
    paddingVisual = Math.max(2, Math.round(basePadding * 0.3))
    gapVisual = Math.max(4, Math.round(baseGap * 0.5))
  }
  // available visual area inside canvas (exclude topbar overlay)
  const availVisualW = Math.max(64, canvasDisplayW - paddingVisual * 2)
  const availVisualH = Math.max(64, canvasDisplayH - topbarVisualH - paddingVisual * 2)
  // compute visual tile size then convert back to logical (canvas) units
  let tileVisual = Math.floor(Math.min((availVisualW - gapVisual * (cols - 1)) / cols, (availVisualH - gapVisual * (rows - 1)) / rows))
  // if still small, reduce padding/gap further to maximize tile
  if (tileVisual < 48) { const reducedPad = Math.max(6, Math.floor(paddingVisual * 0.45)); const reducedGap = Math.max(2, Math.floor(gapVisual * 0.45)); tileVisual = Math.floor(Math.min((canvasDisplayW - reducedPad * 2 - reducedGap * (cols - 1)) / cols, (canvasDisplayH - topbarVisualH - reducedPad * 2 - reducedGap * (rows - 1)) / rows)) }
  // map visual to logical coords used by drawing code
  const tile = Math.max(40, Math.floor(tileVisual / (scale || 1)))
  const gap = Math.max(4, Math.floor(gapVisual / (scale || 1)))
  const padding = Math.max(8, Math.floor(paddingVisual / (scale || 1)))
  // compute grid sizes and center it within the available logical area below the topbar
  const gridW = tile * cols + gap * (cols - 1)
  const gridH = tile * rows + gap * (rows - 1)
  const reservedTopLogical = Math.round((topbarVisualH || 0) / (scale || 1))
  const availLogicalW = Math.max(64, GAME_W - padding * 2)
  const availLogicalH = Math.max(64, GAME_H - reservedTopLogical - padding * 2)
  const startX = padding + Math.round(Math.max(0, (availLogicalW - gridW) / 2))
  const startY = reservedTopLogical + padding + Math.round(Math.max(0, (availLogicalH - gridH) / 2))

  // build atlas for front images for this tile size to optimize draw calls
  try {
    atlasMap.clear()
    const atlasKey = `${tile}x${tile}`
    const atlas = buildAtlas(assets.fronts || [], tile, tile, 4096)
    if (atlas) atlasMap.set(atlasKey, atlas)
  } catch (e) { console.warn('atlas build failed', e) }
  for (let r = 0; r < rows; r++) {
    for (let c = 0; c < cols; c++) {
      const idx = r * cols + c; const pid = ids[idx]; const x = startX + c * (tile + gap); const y = startY + r * (tile + gap)
      const e = ecs.createEntity()
      ecs.addComponent(e, 'transform', { x, y, w: tile, h: tile })
      const front = assets.fronts[pid % assets.fronts.length] || assets.fronts[0]
      ecs.addComponent(e, 'sprite', { front, back: assets.back })
      ecs.addComponent(e, 'card', { pairId: pid, state: 'unflipped', flipProgress: 0, flipping: false, flipTarget: false, isFront: false, matched: false, removing: false, removeProgress: 0, removeDuration: 380 })
      // cache scaled canvases for this sprite size to reduce per-frame scaling
      const t = ecs.getComponent(e, 'transform')
      const s = ecs.getComponent(e, 'sprite')
      const keyF = `${s.front?.src || 'front'}#${t.w}x${t.h}`
      if (!spriteCache.has(keyF)) {
        let ccv
        if (typeof OffscreenCanvas !== 'undefined') {
          ccv = new OffscreenCanvas(t.w, t.h)
          const cctx = ccv.getContext('2d'); if (cctx) { if (cctx.imageSmoothingEnabled !== undefined) cctx.imageSmoothingEnabled = true; if (s.front && s.front.complete) cctx.drawImage(s.front, 0, 0, t.w, t.h) }
        } else {
          ccv = document.createElement('canvas'); ccv.width = t.w; ccv.height = t.h; const cctx = ccv.getContext('2d'); if (cctx) { cctx.imageSmoothingEnabled = true; if (s.front && s.front.complete) cctx.drawImage(s.front, 0, 0, t.w, t.h) }
        }
        spriteCache.set(keyF, ccv)
      }
      // optionally create a horizontally-flipped copy once to avoid per-frame transforms on low-end devices
      if (config && config.theme === 'numbers' && rotateCacheEnabled) {
        const rotKey = `${keyF}#rot`
        if (!spriteCache.has(rotKey)) {
          let rcv
          if (typeof OffscreenCanvas !== 'undefined') {
            rcv = new OffscreenCanvas(t.w, t.h)
            const rctx = rcv.getContext('2d')
            if (rctx) {
              if (rctx.imageSmoothingEnabled !== undefined) rctx.imageSmoothingEnabled = true
              if (s.front && s.front.complete) {
                rctx.save()
                rctx.translate(t.w, 0)
                rctx.scale(-1, 1)
                rctx.drawImage(s.front, 0, 0, t.w, t.h)
                rctx.restore()
              }
            }
          } else {
            rcv = document.createElement('canvas'); rcv.width = t.w; rcv.height = t.h
            const rctx = rcv.getContext('2d')
            if (rctx) {
              rctx.imageSmoothingEnabled = true
              if (s.front && s.front.complete) {
                rctx.save()
                rctx.translate(t.w, 0)
                rctx.scale(-1, 1)
                rctx.drawImage(s.front, 0, 0, t.w, t.h)
                rctx.restore()
              }
            }
          }
          spriteCache.set(rotKey, rcv)
        }
      }
      const keyB = `${s.back?.src || 'back'}#${t.w}x${t.h}`
      if (!spriteCache.has(keyB)) {
        let ccv
        if (typeof OffscreenCanvas !== 'undefined') {
          ccv = new OffscreenCanvas(t.w, t.h)
          const cctx = ccv.getContext('2d'); if (cctx) { if (cctx.imageSmoothingEnabled !== undefined) cctx.imageSmoothingEnabled = true; if (s.back && s.back.complete) cctx.drawImage(s.back, 0, 0, t.w, t.h) }
        } else {
          ccv = document.createElement('canvas'); ccv.width = t.w; ccv.height = t.h; const cctx = ccv.getContext('2d'); if (cctx) { cctx.imageSmoothingEnabled = true; if (s.back && s.back.complete) cctx.drawImage(s.back, 0, 0, t.w, t.h) }
        }
        spriteCache.set(keyB, ccv)
      }
      // push a cached entity object for fast iteration
      entities.push({ id: e, transform: ecs.getComponent(e, 'transform'), card: ecs.getComponent(e, 'card'), sprite: ecs.getComponent(e, 'sprite') })
    }
  }
}

function handlePointer ({ x, y }) {
  if (state.lock) return
  for (let i = 0; i < entities.length; i++) {
    const it = entities[i]; const t = it.transform; const c = it.card; if (c.matched || c.flipping || c.removing) continue
    if (x >= t.x && x <= t.x + t.w && y >= t.y && y <= t.y + t.h) { onCardClicked(it.id); break }
  }
}

function onCardClicked (entity) {
  const card = ecs.getComponent(entity, 'card'); if (!card || card.matched || card.isFront || card.flipping || card.removing) return
  // prevent selecting a third card while two are pending
  if (state.first && state.second) return
  startFlip(entity, true)
  if (!state.startTime) state.startTime = performance.now()
  playFlipSound()
  if (!state.first) { state.first = entity } else if (state.first === entity) return
  else { state.second = entity; state.moves++; /* lock input until comparison resolves to avoid triple-flip */ state.lock = true }
}

function startFlip (entity, toFront) {
  const c = ecs.getComponent(entity, 'card'); if (!c) return; if (c.isFront === !!toFront && !c.flipping) return; c.flipping = true; c.flipTarget = !!toFront // keep current flipProgress so flip can go forward or backward smoothly
}

function update (dt) {
  if (state.startTime) state.elapsed = performance.now() - state.startTime
  // update flip and removal animations
  for (let i = entities.length - 1; i >= 0; i--) {
    const it = entities[i]; const c = it.card
    if (c.flipping) {
      if (c.flipTarget) c.flipProgress += dt / config.flip_duration; else c.flipProgress -= dt / config.flip_duration
      if (c.flipProgress >= 1) { c.flipProgress = 1; c.flipping = false; c.isFront = !!c.flipTarget; c.state = c.isFront ? 'flipped' : 'unflipped' }
      if (c.flipProgress <= 0) { c.flipProgress = 0; c.flipping = false; c.isFront = !!c.flipTarget; c.state = c.isFront ? 'flipped' : 'unflipped' }
    }
    if (c.removing) {
      c.removeProgress += dt / c.removeDuration
      if (c.removeProgress >= 1) { // remove entity
        try { ecs.removeEntity(it.id) } catch (e) {}
        entities.splice(i, 1)
        try { if (window.__latm && typeof window.__latm.__log === 'function') { window.__latm.__log('entityRemoved', { remaining: entities.length }) } } catch (e) {}
        continue
      }
    }
  }

  // matching logic (check after flips finished)
  if (state.first && state.second && !state.comparing) {
    const c1 = ecs.getComponent(state.first, 'card'); const c2 = ecs.getComponent(state.second, 'card')
    if (c1 && c2 && !c1.flipping && !c2.flipping && c1.isFront && c2.isFront) {
      state.comparing = true
      if (c1.pairId === c2.pairId) {
        // mark for animated removal
        c1.matched = c2.matched = true
        c1.removing = c2.removing = true; c1.removeProgress = c2.removeProgress = 0
        // apply configured scoring
        const pts = (config.pointsPerMatch != null) ? Number(config.pointsPerMatch) : 10
        state.score += pts
        state.matchedPairs++
        playMatchSound()
        state.first = state.second = null
        state.comparing = false
        if (state.matchedPairs >= state.totalPairs) playCompleteSound()
        try { if (window.__latm && typeof window.__latm.__log === 'function') { window.__latm.__log('match', { pairId: c1.pairId, matchedPairs: state.matchedPairs, totalPairs: state.totalPairs }) } } catch (e) {}
        // unlock input after match
        state.lock = false
        if (state.matchedPairs >= state.totalPairs) finalizeGame()
      } else { const penalty = (config.penaltyPerMismatch != null) ? Number(config.penaltyPerMismatch) : 1; state.score = Math.max(0, state.score - penalty); state.pendingUnflipUntil = performance.now() + config.match_delay; state.lock = true }
    }
  }

  if (state.pendingUnflipUntil && performance.now() >= state.pendingUnflipUntil) {
    if (state.first && state.second) { startFlip(state.first, false); startFlip(state.second, false) }
    state.pendingUnflipUntil = null; state.lock = false; state.first = state.second = null; state.comparing = false
  }
  if (movesEl) { const mv = state.moves; if (_prevMoves !== mv) { if (movesVal) movesVal.innerText = mv; if (movesVal) movesVal.classList.add('changed'); setTimeout(() => { if (movesVal) movesVal.classList.remove('changed') }, 400); _prevMoves = mv } }
  if (timeEl) { const ttxt = formatTime(state.elapsed); if (_prevTimeText !== ttxt) { if (timeVal) timeVal.innerText = ttxt; if (timeVal) timeVal.classList.add('changed'); setTimeout(() => { if (timeVal) timeVal.classList.remove('changed') }, 400); _prevTimeText = ttxt } }
  if (scoreEl) { const sc = state.score; if (_prevScore !== sc) { if (scoreVal) scoreVal.innerText = sc; if (scoreVal) scoreVal.classList.add('changed'); setTimeout(() => { if (scoreVal) scoreVal.classList.remove('changed') }, 400); _prevScore = sc } }

  // Fallback: if for any reason matching bookkeeping missed the completion
  // (e.g., entities were removed or counters out-of-sync), ensure we still
  // call finalizeGame when all cards are gone or when remaining cards are all matched.
  try {
    if (!state.finished) {
      const hasStarted = state.startTime != null || state.moves > 0 || state.matchedPairs > 0
      if (entities.length === 0 && hasStarted) {
        finalizeGame()
      } else {
        let allMatched = true
        for (let ii = 0; ii < entities.length; ii++) {
          const cc = entities[ii].card
          if (!cc || !cc.matched) { allMatched = false; break }
        }
        if (allMatched && hasStarted) finalizeGame()
      }
    }
  } catch (e) { console.warn('update fallback check failed', e) }
}

function render () {
  ctx.clearRect(0, 0, GAME_W, GAME_H)
  ctx.fillStyle = '#081018'; ctx.fillRect(0, 0, GAME_W, GAME_H)
  // draw cards from cached entities
  for (let i = 0; i < entities.length; i++) {
    const it = entities[i]; const t = it.transform; const c = it.card; const s = it.sprite
    const cx = t.x + t.w / 2; const cy = t.y + t.h / 2
    const p = Math.max(0, Math.min(1, c.flipProgress || 0))
    const flipScale = Math.cos(p * Math.PI)
    const rem = 1 - (c.removeProgress || 0)
    const sx = flipScale * rem; const sy = rem
    ctx.save(); ctx.globalAlpha = rem; ctx.translate(cx, cy); ctx.scale(sx, sy)
    const atlasKey = `${t.w}x${t.h}`
    if (p >= 0.5) {
      // front face - prefer rotated cached sprite for numbers when available
      const key = `${s.front?.src || 'front'}#${t.w}x${t.h}`
      const rotKey = `${key}#rot`
      if (config && config.theme === 'numbers' && rotateCacheEnabled && spriteCache.has(rotKey)) {
        const rotImg = spriteCache.get(rotKey)
        if (rotImg) ctx.drawImage(rotImg, -t.w / 2, -t.h / 2, t.w, t.h)
      } else {
        // fallback: use atlas when available, rotating at render-time if needed
        const atlas = atlasMap.get(atlasKey)
        if (atlas) {
          const frame = atlas.frames.get(s.front?.src)
          if (frame) {
            try {
              if (config && config.theme === 'numbers' && !rotateCacheEnabled) { ctx.scale(-1, 1) }
              ctx.drawImage(atlas.canvas, frame.x, frame.y, frame.w, frame.h, -t.w / 2, -t.h / 2, t.w, t.h)
            } catch (e) {
              // fallback to cache or direct image
              const cached = spriteCache.get(key)
              if (cached) ctx.drawImage(cached, -t.w / 2, -t.h / 2, t.w, t.h)
              else if (s.front && s.front.complete) ctx.drawImage(s.front, -t.w / 2, -t.h / 2, t.w, t.h)
            }
          } else {
            const cached = spriteCache.get(key)
            if (cached) { if (config && config.theme === 'numbers' && !rotateCacheEnabled) ctx.scale(-1, 1); ctx.drawImage(cached, -t.w / 2, -t.h / 2, t.w, t.h) } else { if (s.front && s.front.complete) { if (config && config.theme === 'numbers' && !rotateCacheEnabled) ctx.scale(-1, 1); ctx.drawImage(s.front, -t.w / 2, -t.h / 2, t.w, t.h) } }
          }
        } else {
          // no atlas available - fallback to cache or direct image
          const cached = spriteCache.get(key)
          if (cached) { if (config && config.theme === 'numbers' && !rotateCacheEnabled) ctx.scale(-1, 1); ctx.drawImage(cached, -t.w / 2, -t.h / 2, t.w, t.h) } else if (s.front && s.front.complete) { if (config && config.theme === 'numbers' && !rotateCacheEnabled) ctx.scale(-1, 1); ctx.drawImage(s.front, -t.w / 2, -t.h / 2, t.w, t.h) }
        }
      }
    } else {
      // back face
      const key = `${s.back?.src || 'back'}#${t.w}x${t.h}`
      const cached = spriteCache.get(key)
      if (cached) ctx.drawImage(cached, -t.w / 2, -t.h / 2, t.w, t.h)
      else if (s.back && s.back.complete) ctx.drawImage(s.back, -t.w / 2, -t.h / 2, t.w, t.h)
    }
    ctx.restore()
  }
}

/* Enhanced Audio SFX (procedural using WebAudio) */
const AudioCtx = window.AudioContext || window.webkitAudioContext; const audioCtx = (AudioCtx ? new AudioCtx() : null)
function ensureAudio () { if (!audioCtx) return false; if (audioCtx.state === 'suspended') audioCtx.resume().catch(() => {}); if (!sfxGain && audioCtx) { sfxGain = audioCtx.createGain(); sfxGain.gain.value = (config.sfxVolume != null) ? Number(config.sfxVolume) : 0.22; sfxGain.connect(audioCtx.destination) } return true }
function playFlipSound () { if (!ensureAudio()) return; if (config.sfxEnabled === false) return; const now = audioCtx.currentTime; const o = audioCtx.createOscillator(); const g = audioCtx.createGain(); o.type = 'triangle'; o.frequency.setValueAtTime(900, now); o.frequency.exponentialRampToValueAtTime(1600, now + 0.06); g.gain.setValueAtTime(0.0001, now); g.gain.exponentialRampToValueAtTime(0.12, now + 0.01); g.gain.exponentialRampToValueAtTime(0.0001, now + 0.13); o.connect(g); if (sfxGain) g.connect(sfxGain); else g.connect(audioCtx.destination); o.start(now); o.stop(now + 0.14) }
function playMatchSound () { if (!ensureAudio()) return; if (config.sfxEnabled === false) return; const now = audioCtx.currentTime; const freqs = [440, 660, 880]; const master = audioCtx.createGain(); master.gain.value = 0.0001; master.gain.exponentialRampToValueAtTime(0.22, now + 0.01); master.gain.exponentialRampToValueAtTime(0.0001, now + 0.32); if (sfxGain) master.connect(sfxGain); else master.connect(audioCtx.destination); for (const f of freqs) { const o = audioCtx.createOscillator(); o.type = 'sine'; o.frequency.value = f; o.connect(master); o.start(now); o.stop(now + 0.33) } }
function playCompleteSound () { if (!ensureAudio()) return; if (config.sfxEnabled === false) return; const now = audioCtx.currentTime; const master = audioCtx.createGain(); master.gain.setValueAtTime(0.0001, now); master.gain.exponentialRampToValueAtTime(0.22, now + 0.02); master.gain.exponentialRampToValueAtTime(0.0001, now + 1.0); if (sfxGain) master.connect(sfxGain); else master.connect(audioCtx.destination); const seq = [600, 800, 1000, 1400]; let t = now; for (const f of seq) { const o = audioCtx.createOscillator(); o.type = 'sawtooth'; o.frequency.setValueAtTime(f, t); o.connect(master); o.start(t); o.stop(t + 0.18); t += 0.12 } }

// Expose test helpers for automated UI tests and debugging (development only)
try {
  window.__latm = window.__latm || {}
  // lightweight in-page log collector for remote debugging
  try {
    window.__latm._logs = window.__latm._logs || []
    window.__latm.__log = function (type, payload) { try { const e = { ts: Date.now(), type: String(type), payload }; window.__latm._logs.push(e); if (window.__latm._logs.length > 2000) window.__latm._logs.shift() } catch (er) {} }
    window.__latm.getLogs = function () { try { return (window.__latm._logs || []).slice() } catch (e) { return [] } }
    window.__latm.clearLogs = function () { try { window.__latm._logs = []; return true } catch (e) { return false } }
  } catch (e) {}
  window.__latm.getState = function () { try { return { state, config } } catch (e) { return null } }
  window.__latm.finalizeGame = function () { try { finalizeGame(); return true } catch (e) { return false } }
  window.__latm.showSaveConfirm = function () { try { showSaveConfirm(pendingEntry); return true } catch (e) { return false } }
  window.__latm.showRestartConfirm = function () { try { showRestartConfirm(); return true } catch (e) { return false } }
  window.__latm.startNewGame = function () { try { startNewGame(); return true } catch (e) { return false } }
  window.__latm.unlock = function () { try { state.lock = false; state.finished = false; pendingEntry = null; return true } catch (e) { return false } }
  window.__latm.untrapUI = function () {
    try {
    // remove force style if any
      try { const fs = document.getElementById('latm-modal-force-style'); if (fs && fs.parentNode) fs.parentNode.removeChild(fs) } catch (e) {}
      // close any visible modal overlays
      try { const overlays = document.querySelectorAll('.modal-overlay'); overlays.forEach(o => { try { if (o._enforce) { try { if (o._enforce.mo) o._enforce.mo.disconnect() } catch (e) {} try { if (o._enforce.bodyMo) o._enforce.bodyMo.disconnect() } catch (e) {} try { if (o._enforce.cleanupTimer) clearTimeout(o._enforce.cleanupTimer) } catch (e) {} o._enforce = null } o.classList.remove('show'); o.style.display = 'none'; const handlers = o._handlers || []; handlers.forEach(h => { try { h.el.removeEventListener(h.type, h.fn) } catch (e) {} }); o._handlers = [] } catch (err) {} }) } catch (e) {}
      // ensure game unlocked
      try { state.lock = false; state.finished = false; pendingEntry = null } catch (e) {}
      return true
    } catch (err) { return false }
  }
} catch (e) {}
