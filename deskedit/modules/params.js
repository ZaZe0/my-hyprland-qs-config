.pragma library

function names() { return {
    x: "X", y: "Y", width: "Width", height: "Height", anchor: "Anchor", opacity: "Opacity", radius: "Radius",
    zOffset: "Above / below", followLayer: "Move like layer", parallax: "Move with parallax", enabled: "On",
    color: "Color", size: "Size", gap: "Gap", speed: "Speed", fadeMs: "Fade, ms", delayMs: "Delay, ms",
    fontFamily: "Font", bold: "Bold", italic: "Italic", borderWidth: "Border width", borderColor: "Border color", borderAlpha: "Border opacity",
    background: "Background", backgroundAlpha: "Background opacity", text: "Text color", textAlpha: "Text opacity", border: "Border color",
    mode: "Mode", source: "Source", ignore: "Hide these sources", pollMs: "Update, ms", direction: "Direction",
    rotation: "Rotation, °", scale: "Scale", mirror: "Mirror", fit: "Fit", smooth: "Smooth", animated: "Animated (gif)",
    playing: "Play the animation", hit: "Click area", hitAlpha: "Click alpha threshold", pointer: "Hand cursor",
    loop: "Loop", muted: "Muted", volume: "Volume", autoplay: "Autoplay", clickToPause: "Click to pause",
    "onClick.left": "Left click", "onClick.right": "Right click", "onClick.middle": "Middle click",
    controls: "Controls", "controls.pause": "Pause", "controls.seek": "Seek bar", "controls.volume": "Volume", "controls.always": "Always visible",
    "controls.color": "Color", "controls.margin": "Margin", "controls.height": "Height", "controls.backgroundColor": "Background color",
    "controls.backgroundAlpha": "Background opacity", "controls.volumeWidth": "Volume width",
    format: "Time format", "font.family": "Font",
    style: "Style", count: "Number of bars", bidirectional: "Both ways", maxHeight: "Max height", spacing: "Gap", overflow: "Past the screen edges",
    offsetY: "Offset from the bottom", gain: "Gain", animMs: "Smoothing, ms", colorMode: "Color mode", colorLow: "Bass color", colorHigh: "Highs color",
    edgeOpacity: "Tip opacity", centerOpacity: "Base opacity", colorTop: "Top color", colorBottom: "Bottom color",
    points: "Number of points", fillOpacity: "Fill opacity", lineWidth: "Line width", lineOpacity: "Line opacity", gapX: "Horizontal gap",
    stem: "Stem width", head: "Head size", spin: "Spin, °/s", waves: "Number of waves",
    left: "Left margin", right: "Right margin", bleed: "Hide behind the edge", barsWidth: "Bar length", barsHeight: "Bar height", bars: "Bars per side", barGap: "Bar gap",
    strings: "Number of strings", stringGap: "String gap", thick: "Bass string width", thin: "High string width", nut: "Nut", amplitude: "Amplitude",
    sensitivity: "Sensitivity", decayMs: "Decay, ms", hum: "Idle hum", holdMs: "Hold at the top, ms", fallSpeed: "Fall speed",
    bands: "Bands", "pulse.bands": "Bass share", minLevel: "Min level", minGapMs: "Gap between flashes, ms", glowBoost: "Glow flash", scaleBoost: "Bounce",
    threshold: "Silence threshold", floor: "Floor", "scroll.source": "What the wave carries", blur: "Blur", "glow.radius": "Glow size",
    framerate: "Frames per second", noiseReduction: "Noise reduction", input: "Sound system", "cava.source": "Sound source",
    maxCards: "Max cards", hideWhenIdle: "Hide without players", hideStopped: "Hide stopped", dedupe: "Hide duplicates", cover: "Cover", time: "Time",
    titleAlpha: "Title opacity", artistAlpha: "Artist opacity", timeAlpha: "Time opacity", "colors.cover": "Color without a cover", coverAlpha: "Cover opacity",
    progress: "Seek bar color", progressAlpha: "Seek bar opacity", progressTrackAlpha: "Track opacity", button: "Button color", buttonAlpha: "Button opacity",
    buttonBorderAlpha: "Button border opacity", icon: "Icon color", iconAlpha: "Icon opacity",
    cardRadius: "Card radius", coverMargin: "Cover margin", coverRadius: "Cover radius", titleSize: "Title size", artistSize: "Artist size", timeSize: "Time size",
    iconSize: "Icon size", playIconSize: "▶ icon", playButtonSize: "▶ button", buttonSpacing: "Button spacing", buttonsBottomMargin: "Buttons from the bottom",
    progressHeight: "Seek bar height", seekKnobSize: "Seek knob", idleIconSize: "Idle icon size", idleTextSize: "Idle text size",
    idleText: "Idle text", idleIcon: "Idle icon", coverPlaceholder: "Icon without a cover", unknownTrack: "Unknown track",
    startCollapsed: "Start folded", hideButtonSize: "Button size", hideButtonAlwaysVisible: "Button always visible", hideIcon: "Fold icon", expandIcon: "Unfold icon", holdAllMs: "Hold to fold all, ms",
    keepPausedOnSkip: "Stay paused on ⏮ ⏭", appearMs: "Appear, ms", collapseMs: "Fold, ms", trackChangeMs: "Track change, ms", trackSlidePx: "Track slide, px", buttonAnimMs: "Buttons, ms",
    hoverScale: "Hover scale", pressScale: "Press scale", progressAnimMs: "Seek bar, ms", idlePulse: "Idle pulse",
    alwaysVisible: "Always visible", wheel: "Wheel", wheelStep: "Wheel step", margin: "Margin",
    "player.style": "Style", "disc.spinSec": "Spin, s (0 = still)", "disc.color": "Disc color", "progress.style": "Seek bar style", segments: "Segments", marquee: "Rolling title",
    title: "Title", artist: "Artist", buttons: "Buttons", "show.progress": "Seek bar", "show.background": "Card background", "show.extra": "Shuffle and repeat",
    fromCover: "Colors from the cover", backdrop: "Blurred cover behind",
    hideWhenPaused: "Hide on pause", follow: "Follow", server: "Server", timeoutMs: "Timeout, ms", durationTolerance: "Duration tolerance, s", preferSynced: "Prefer synced",
    cleanTitle: "Clean the title", retryMs: "Retry, ms", debounceMs: "Wait after a change, ms", offsetMs: "Lyrics offset, ms", tickMs: "Line check, ms",
    highlight: "Highlight", introFrac: "Intro", outroFrac: "Outro", pauseWeight: "Pause between verses", hintMs: "Hint, ms",
    position: "Current line position", padding: "Margin", visibleLines: "Visible lines", fadeStep: "Fade step", minAlpha: "Min opacity", pastAlpha: "Sung lines",
    letterSpacing: "Letter spacing", align: "Align", lineSpacing: "Line spacing", currentScale: "Current line scale", "text.style": "Outline / shadow", styleColor: "Outline color", styleAlpha: "Outline opacity",
    showNext: "Show the next line", nextAlpha: "Next line opacity", nextScale: "Next line scale", current: "Current line color", currentAlpha: "Current line opacity",
    notice: "Notice color", noticeAlpha: "Notice opacity", alpha: "Opacity", showMs: "Show for, ms", showLoading: "Show that it is searching",
    notFound: "Not found", instrumental: "Instrumental", error: "Error", loading: "Loading", plainHint: "Not synced", interlude: "Empty line",
    scrollMs: "Scroll, ms", scaleMs: "Scale, ms", colorMs: "Color change, ms", lineChangeMs: "Line change, ms", slidePx: "Line slide, px",
    spread: "Who goes where", pivot: "Still depth", backForce: "Far layers force", motion: "Motion style", axis: "Motion axis", bounce: "Bounce", lag: "Lag of far layers", deadZone: "Calm middle", drift: "Own drift", driftSec: "Drift circle, s",
    strength: "Strength, px", invert: "Towards the cursor", smoothMs: "Smoothing, ms", crop: "Fill the screen", depth: "Depth (0…1)", file: "File",
    hideAfterMs: "Hide after, ms", instantMs: "Counts as stopped, ms", debug: "Write to the console"
} }

function groups() { return {
    "": "Main", font: "Font", onClick: "Click", controls: "Controls", bars: "Bars", wave: "Wave", blocks: "Blocks", dots: "Dots", lollipop: "Lollipops", circle: "Circle",
    strings: "Strings", guitar: "Guitar", peaks: "Peaks", pulse: "Bass pulse", silence: "Fade in silence", scroll: "Running wave", glow: "Glow", cava: "Sound (cava)",
    stack: "Several players", show: "What to show", colors: "Colors", sizes: "Sizes", text: "Text", collapse: "Folding", behavior: "Behavior", timing: "Time",
    animation: "Animation", volume: "Volume", source: "Source", fetch: "Lyrics search", sync: "Sync", plain: "Lyrics without timing", layout: "Layout", line: "One line mode",
    disc: "Vinyl / reels", progress: "Seek bar", place: "Parts: position and size", background: "Background", notice: "Notices", texts: "Notice texts"
} }

function choices() {
    const tl = [["top-left", "corner"], ["center", "center"]]
    return {
        anchor: tl,
        fit: [["contain", "contain"], ["cover", "cover"], ["stretch", "stretch"], ["none", "as is"]],
        hit: [["box", "whole widget"], ["alpha", "only the visible part"]],
        style: [["bars", "bars"], ["wave", "wave"], ["blocks", "blocks"], ["dots", "dots"], ["lollipop", "lollipops"], ["circle", "circle"], ["ribbons", "ribbons"], ["strings", "strings"], ["guitar", "guitar"]],
        "bars.colorMode": [["frequency", "by frequency"], ["height", "by height"]],
        "guitar.direction": [["inward", "from the edges"], ["up", "up"]],
        "scroll.direction": [["left", "left"], ["right", "right"], ["center", "from the center"], ["edges", "to the center"]],
        "scroll.source": [["average", "all sound"], ["bass", "bass"], ["peak", "the loudest"]],
        "cava.input": ["pipewire", "pulse", "alsa", "jack", "fifo", "sndio", "oss", "portaudio"].map(x => [x, x]),
        "player.style": [["card", "card"], ["row", "row"], ["bar", "bar"], ["poster", "poster"], ["vinyl", "vinyl"], ["circle", "circle"], ["cassette", "cassette"], ["minimal", "text only"]],
        "progress.style": [["line", "line"], ["wave", "wave"], ["segments", "segments"]],
        "player.text.align": [["auto", "as in the style"], ["left", "left"], ["center", "center"], ["right", "right"]],
        "stack.direction": [["right", "right"], ["left", "left"], ["down", "down"], ["up", "up"], ["both-horizontal", "both sides"], ["both-vertical", "up and down"]],
        "silence.follow": [["sound", "sound"], ["player", "player"]],
        "plain.mode": [["estimate", "estimate"], ["hidden", "hide"]],
        "layout.mode": [["list", "list"], ["line", "one line"]],
        "text.align": [["left", "left"], ["center", "center"], ["right", "right"]],
        "text.style": [["normal", "none"], ["outline", "outline"], ["raised", "shadow below"], ["sunken", "shadow above"]],
        motion: [["smooth", "smooth"], ["spring", "spring"], ["snake", "snake"], ["swirl", "swirl"], ["push", "push"], ["edges", "from the edges"], ["drift", "drift"]],
        spread: [["normal", "all one way"], ["opposite", "opposite"], ["reverse", "far ones more"], ["alternate", "every other"], ["fan", "fan"],
                 ["side", "far ones sideways"], ["spiral", "spiral"], ["sandwich", "middle ones back"], ["weave", "weave"]],
        axis: [["both", "both"], ["x", "only sideways"], ["y", "only up and down"]],
        mode: [["visible", "visible"], ["idle", "hide when idle"], ["instant", "only while moving"], ["hidden", "never"]]
    }
}

function limits() { return {
    x: [-9999, 9999, 1], y: [-9999, 9999, 1], zOffset: [-99, 99, 0.1], rotation: [-360, 360, 1], scale: [0.05, 20, 0.05], volume: [0, 1, 0.05], hitAlpha: [0, 255, 5],
    offsetY: [-9999, 9999, 1], overflow: [-9999, 9999, 1], spin: [-360, 360, 1], letterSpacing: [-20, 99, 0.5], lineSpacing: [-50, 300, 1], offsetMs: [-60000, 60000, 50],
    count: [1, 512, 1], gain: [0, 20, 0.1], noiseReduction: [0, 100, 1], framerate: [1, 240, 5], floor: [0, 95, 1], threshold: [0, 100, 1], blur: [0, 1, 0.05],
    "pulse.bands": [0.01, 1, 0.01], minLevel: [0, 1, 0.05], glowBoost: [0, 5, 0.1], scaleBoost: [0, 2, 0.01], position: [0, 1, 0.05], fadeStep: [0, 1, 0.02],
    introFrac: [0, 0.9, 0.01], outroFrac: [0, 0.9, 0.01], wheelStep: [0.01, 1, 0.01], depth: [0, 1, 0.05], hoverScale: [0.5, 3, 0.02], pressScale: [0.1, 1, 0.02],
    currentScale: [0.5, 4, 0.05], nextScale: [0.1, 3, 0.05], fallSpeed: [0.01, 20, 0.1], hum: [0, 5, 0.05], strings: [1, 40, 1], "font.size": [8, 2000, 1],
    pivot: [0.05, 0.95, 0.05], backForce: [0, 1, 0.05], bounce: [0, 0.95, 0.05], lag: [1, 20, 0.5], deadZone: [0, 0.95, 0.05], drift: [0, 1, 0.05], driftSec: [1, 600, 1],
    backdrop: [0, 1, 0.05], segments: [2, 200, 1], "disc.spinSec": [0, 60, 0.5],
    "video.speed": [0.1, 8, 0.1], "layer.speed": [-2000, 2000, 1], "layer.scale": [0.05, 20, 0.05]
} }

function extra(kind, w, h) {
    const place = { zOffset: 0, followLayer: null, parallax: true }
    if (kind === "visualizer") return Object.assign({ style: "bars", "circle.x": Math.round(w / 2), "circle.y": Math.round(h / 2) }, place)
    if (kind === "parallax") return { pollMs: 33 }
    if (kind === "cursor") return {}
    if (kind === "layer") return { crop: false, x: 0, y: 0, scale: 1, opacity: 1, speed: 0, depth: null }
    if (kind === "image" || kind === "video") return Object.assign({ "onClick.left": "", "onClick.right": "", "onClick.middle": "" }, place)
    return place
}

function playerSizes() { return { card: [200, 350], row: [440, 160], bar: [640, 76], poster: [280, 380], vinyl: [360, 420], circle: [300, 300], cassette: [400, 260], minimal: [420, 140] } }
function partNames() { return { cover: "Cover", info: "Title", progress: "Seek bar", time: "Time", buttons: "Buttons", volume: "Volume" } }

function build(kind, sec, defs, notes, w, h) {
    sec = sec || {}
    const item = kind === "image" || kind === "video", N = names(), C = choices(), L = limits(), G = groups()
    const all = {}, ex = extra(kind, w, h)
    const see = (t, d) => { if (!(t in all)) all[t] = { def: d }; else if (all[t].def === undefined) all[t].def = d }
    const flat = (o, fn) => { for (const k in o) { if (o[k] && typeof o[k] === "object" && !Array.isArray(o[k])) { for (const j in o[k]) fn(k + "." + j, o[k][j]) } else fn(k, o[k]) } }
    ;["x", "y", "width", "height", "anchor"].forEach(k => { if (kind !== "parallax" && kind !== "cursor" && kind !== "layer" && kind !== "visualizer") see(k) })
    if (kind === "clock" || kind === "player") { delete all.width; delete all.height }
    if (kind === "player") { delete all.anchor; see("width"); see("height") }
    if (kind === "visualizer") see("style")
    for (const t in notes) see(t)
    for (const t in defs) see(t, defs[t])
    for (const t in ex) see(t, ex[t])
    if (kind === "video") {
        const c = sec.controls
        see("controls", false)
        if (c) { const o = { pause: true, seek: true, volume: true, always: false, color: "#ffffff", margin: 10, height: 32, backgroundColor: "#000000", backgroundAlpha: 0.45, volumeWidth: 70 }; for (const k in o) see("controls." + k, o[k]) }
    }
    if (kind === "image") {
        const gif = /\.(gif|apng|webp)$/i.test(String(sec.source || ""))
        see("animated", gif); all.animated.def = gif
        see("hit", "alpha"); all.hit.def = (sec.animated === undefined ? gif : sec.animated) ? "box" : "alpha"
    }
    if (kind === "video") { see("hit", "box"); all.hit.def = "box" }
    flat(sec, t => see(t))

    const skip = ["type", "enabled", "source", "file", "atLayer", "afterLayer", "layers", "items", "_src", "onClick"].concat(
        kind === "image" ? ["loop", "muted", "volume", "autoplay", "clickToPause", "speed", "controls"] : kind === "video" ? ["smooth", "animated", "playing", "hitAlpha"] : [])
    const styles = { wave: ["wave", "ribbons"], blocks: ["blocks"], dots: ["dots"], lollipop: ["lollipop"], circle: ["circle"], strings: ["strings"], guitar: ["guitar"], peaks: ["bars", "wave", "blocks", "dots", "lollipop"] }
    const motions = { bounce: "spring swirl", lag: "snake", deadZone: "edges", drift: "drift", driftSec: "drift" }
    const st = String(sec.style || (kind === "player" ? "card" : "bars")), out = [], at = {}
    for (const t in all) {
        const dot = t.indexOf("."), g = dot < 0 ? "" : t.slice(0, dot), key = t.slice(dot + 1)
        if (!g && skip.indexOf(t) >= 0) continue
        if (item && g && g !== "onClick" && g !== "controls") continue
        if (kind === "image" && g === "controls") continue
        if (kind === "visualizer" && styles[g] && styles[g].indexOf(st) < 0) continue
        if (g === "place") continue
        if (kind === "player" && g === "disc" && st !== "vinyl" && st !== "cassette") continue
        if (kind === "player" && g === "collapse" && (st === "bar" || st === "minimal")) continue
        if (kind === "parallax" && motions[t] && motions[t].split(" ").indexOf(String(sec.motion || "smooth")) < 0) continue
        if (kind === "parallax" && (t === "pivot" || t === "backForce") && sec.spread !== "opposite") continue
        const cur = g ? (sec[g] && typeof sec[g] === "object" ? sec[g][key] : undefined) : sec[t]
        const def = all[t].def, sample = def !== undefined && def !== null ? def : cur
        const r = { t: t, label: N[kind + "." + t] || N[t] || N[key] || key, note: (notes[t] || "").replace(/\s*--.*$/, ""), def: def === undefined ? null : def }
        const ch = t === "mode" && kind !== "cursor" ? null : C[kind + "." + t] || C[t]
        if (ch) { r.type = "choice"; r.list = kind === "video" && t === "fit" ? ch.slice(0, 3) : ch; if (r.def === null) r.def = ch[0][0] }
        else if (g === "onClick") r.type = "cmd"
        else if (t === "followLayer" || (kind === "layer" && t === "depth")) { r.type = "optnum"; r.hint = "auto" }
        else if (/^(family|fontFamily)$/.test(key)) r.type = "font"
        else if (t === "controls") r.type = "controls"
        else if (typeof sample === "boolean") r.type = "bool"
        else if (Array.isArray(sample)) r.type = "list"
        else if (typeof sample === "number" || sample === undefined) {
            r.type = "num"
            if (r.def === null) r.def = 0
            const s = Number(sample || 0), frac = Math.round(s) !== s || (typeof cur === "number" && Math.round(cur) !== cur)
            const lim = L[kind + "." + t] || L[t] || L[key] || (/(alpha|opacity)$/i.test(key) ? [0, 1, 0.05] : /Ms$/.test(key) ? [0, 600000, s >= 200 ? 50 : 10] : [0, 99999, frac ? 0.1 : 1])
            r.min = lim[0]; r.max = lim[1]; r.step = lim[2]
        }
        else if (/^#[0-9a-f]{3,8}$/i.test(String(sample)) || /^#/.test(String(cur)) || /color/i.test(key)) r.type = "color"
        else r.type = "text"
        if (at[g] === undefined) { at[g] = out.length; out.push({ key: g, title: G[g] || g, rows: [] }) }
        out[at[g]].rows.push(r)
    }
    if (kind === "player") {
        const PN = partNames(), rows = []
        for (const k in PN) {
            if (k === "progress" && st === "circle") continue
            rows.push({ t: "place." + st + "." + k + "X", label: PN[k] + ": X", note: "", def: 0, type: "num", min: -2000, max: 2000, step: 1 },
                { t: "place." + st + "." + k + "Y", label: PN[k] + ": Y", note: "", def: 0, type: "num", min: -2000, max: 2000, step: 1 },
                { t: "place." + st + "." + k + "Size", label: PN[k] + ": size", note: "", def: 1, type: "num", min: 0.1, max: 6, step: 0.05 })
        }
        out.splice(1, 0, { key: "place", title: G.place, rows: rows })
    }
    if (kind !== "parallax" && kind !== "cursor" && kind !== "layer" && at[""] !== undefined) {
        const m = out[at[""]].rows, i = m.findIndex(r => r.t === "zOffset")
        m.splice(i < 0 ? m.length : i, 0, { t: "@layer", label: "Layer", type: "layer", def: 0, note: "" })
    }
    return out
}

function defaults(src, scanQml) {
    const out = {}
    const take = (kind, text, root) => scanQml(text, root).forEach(r => {
        const t = r.path.slice(r.path[1] === "items" ? 3 : 1).join(".")
        out[kind] = out[kind] || {}
        if (!(t in out[kind])) out[kind][t] = r.def
    })
    take("clock", src.Clock, "clock"); take("player", src.Player, "player"); take("lyrics", src.Lyrics, "lyrics")
    take("visualizer", src.Visualizer + "\n" + src.VisStyles, "visualizer")
    take("parallax", src.Parallax, "parallax"); take("cursor", src.Cursor, "cursor")
    take("image", src.Widgets, "widgets"); take("video", src.Widgets, "widgets"); take("video", src.VideoWidget, "video")
    return out
}
