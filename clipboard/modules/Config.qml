import Quickshell
import Quickshell.Io
import QtQuick

Item {
    id: conf

    property var data_: ({})

    function stripJsonc(src) {
        let out = "", i = 0, inStr = false
        const n = src.length
        while (i < n) {
            const c = src[i], nx = src[i + 1]
            if (inStr) {
                out += c
                if (c === "\\") { out += nx || ""; i += 2; continue }
                if (c === "\"") inStr = false
                i++; continue
            }
            if (c === "\"") { inStr = true; out += c; i++; continue }
            if (c === "/" && nx === "/") { while (i < n && src[i] !== "\n") i++; continue }
            if (c === "/" && nx === "*") { const e = src.indexOf("*/", i + 2); i = e < 0 ? n : e + 2; continue }
            out += c; i++
        }
        let res = ""
        inStr = false
        for (let j = 0; j < out.length; j++) {
            const c = out[j]
            if (inStr) {
                res += c
                if (c === "\\") { res += out[j + 1] || ""; j++; continue }
                if (c === "\"") inStr = false
                continue
            }
            if (c === "\"") { inStr = true; res += c; continue }
            if (c === ",") {
                let k = j + 1
                while (k < out.length && /\s/.test(out[k])) k++
                if (out[k] === "}" || out[k] === "]") continue
            }
            res += c
        }
        return res
    }

    FileView {
        path: Quickshell.shellPath("settings.json")
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                conf.data_ = JSON.parse(conf.stripJsonc(text()))
            } catch (e) {
                console.warn("[clipboard] settings.json: " + e)
            }
        }
    }

    function get(path, def) {
        let o = data_
        const parts = String(path).split(".")
        for (let i = 0; i < parts.length; i++) {
            if (o === null || o === undefined || typeof o !== "object") return def
            o = o[parts[i]]
        }
        return (o === undefined || o === null) ? def : o
    }
    function num(path, def) { const v = Number(get(path, def)); return isNaN(v) ? def : v }
    function txt(key, def) { return String(get("labels." + key, def)) }
    function fs(key, def) { return Math.max(1, Math.round(num("fonts.sizes." + key, def))) }

    readonly property var defaults: ({
        background: "#0f2236", card: "#1b3550", accent: "#f2b48c", accent2: "#5ec4d8",
        onAccent: "#2a1a12", text: "#f3ece6", subtext: "#9fb3c4", danger: "#e88a8a"
    })
    function col(name) {
        const c = get("colors." + name, undefined)
        if (c !== undefined) return Qt.color(c)
        return Qt.color(defaults[name] !== undefined ? defaults[name] : name)
    }
    function alpha(c, a) { const q = Qt.color(c); return Qt.rgba(q.r, q.g, q.b, q.a * a) }

    readonly property color cBg: col("background")
    readonly property color cCard: col("card")
    readonly property color cAccent: col("accent")
    readonly property color cAccent2: col("accent2")
    readonly property color cOnAccent: col("onAccent")
    readonly property color cText: col("text")
    readonly property color cSub: col("subtext")
    readonly property color cDanger: col("danger")
    readonly property string textFont: get("fonts.text", "")
    readonly property string iconFont: get("fonts.icons", "JetBrainsMono Nerd Font")

    readonly property var border: ({
        width: num("panel.border.width", 2),
        color: col(get("panel.border.color", "accent")),
        color2: get("panel.border.color2", "accent2") === "" ? "" : col(get("panel.border.color2", "accent2")),
        angle: num("panel.border.angle", 90),
        opacity: num("panel.border.opacity", 0.8),
        radius: num("panel.border.radius", 22),
        glow: num("panel.border.glow", 5),
        glowColor: col(get("panel.border.glowColor", "accent2")),
        glowOpacity: num("panel.border.glowOpacity", 0.35)
    })
}
