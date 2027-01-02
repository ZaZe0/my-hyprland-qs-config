import Quickshell
import Quickshell.Io
import QtQuick
import "scan.js" as Scan
import "items.js" as Items
import "params.js" as Params

Item {
    id: st

    required property var conf
    required property string dir
    property var geo: null
    property var base: null
    property var cur: null
    property string baseText: ""
    property var undoList: []
    property var redoList: []
    property string lastKey: ""
    property real lastAt: 0
    property string error: ""
    property bool kept: false
    readonly property string draft: cur ? JSON.stringify(cur) : ""
    readonly property string saved: base ? JSON.stringify(base) : ""
    readonly property bool pending: draft !== saved
    readonly property real scrW: geo ? geo.w : 1920
    readonly property real scrH: geo ? geo.h : 1080

    FileView {
        id: file
        path: st.dir ? st.dir + "/settings.json" : ""
        blockWrites: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            if (st.pending)
                return;
            try {
                st.take(text());
                st.error = "";
            } catch (e) {
                st.error = "Error in the wallpaper settings.json: " + e.message;
            }
        }
        onLoadFailed: st.error = "Can't read " + path
        onSaveFailed: {
            st.writeFailed = true;
            st.error = "Can't write " + path;
        }
    }
    property bool writeFailed: false
    property bool stale: false
    function reload() {
        cur = base;
        file.reload();
        try {
            take(file.text());
            error = "";
        } catch (e) {
            error = "Error in the wallpaper settings.json: " + e.message;
        }
    }
    function take(text) {
        const doc = Items.tag(Scan.parse(text).value);
        stale = false;
        baseText = text;
        base = doc;
        cur = doc;
        // old steps belong to the old file
        undoList = [];
        redoList = [];
        lastKey = "";
    }

    function at(p) {
        let o = cur;
        for (let i = 0; i < p.length; i++) {
            if (o === null || o === undefined || typeof o !== "object")
                return undefined;
            o = o[p[i]];
        }
        return o;
    }
    function val(p, def) {
        const v = at(p);
        return v === undefined || v === null ? def : v;
    }
    function num(p, def) {
        const v = Number(val(p, def));
        return isNaN(v) ? def : v;
    }
    function setIn(o, p, v, i) {
        if (i === p.length)
            return v;
        const c = Array.isArray(o) ? o.slice() : o && typeof o === "object" ? Object.assign({}, o) : typeof p[i] === "number" ? [] : {};
        const n = setIn(c[p[i]], p, v, i + 1);
        if (n === null || n === undefined)
            delete c[p[i]];
        else
            c[p[i]] = n;
        return c;
    }
    function mark(key) {
        const now = Date.now();
        if (!key || key !== lastKey || now - lastAt > 700)
            undoList = undoList.concat([cur]);
        lastKey = key;
        lastAt = now;
        redoList = [];
    }
    function put(list) {
        let d = cur;
        list.forEach(x => {
            const was = at(x[0]);
            if (was === undefined && (x[1] === null || (x[2] !== undefined && x[1] === x[2])))
                return;
            d = setIn(d, x[0], x[1], 0);
        });
        cur = d;
    }
    function undo() {
        if (!undoList.length)
            return;
        redoList = redoList.concat([cur]);
        cur = undoList[undoList.length - 1];
        undoList = undoList.slice(0, -1);
        lastKey = "";
    }
    function redo() {
        if (!redoList.length)
            return;
        undoList = undoList.concat([cur]);
        cur = redoList[redoList.length - 1];
        redoList = redoList.slice(0, -1);
        lastKey = "";
    }

    readonly property var modules: ["clock", "player", "lyrics", "visualizer"]
    readonly property string idKey: {
        if (!cur)
            return "";
        const out = [];
        modules.forEach(m => {
            out.push(m);
            list("copies").forEach((c, i) => {
                if (c && c.type === m)
                    out.push("copies." + i);
            });
        });
        list("widgets.items").forEach((c, i) => out.push("widgets.items." + i));
        return out.join("\n");
    }
    readonly property var ids: idKey ? idKey.split("\n") : []
    readonly property var allIds: ids.length ? ["parallax"].concat(ids, ["cursor"]) : []
    function list(name) {
        const l = at(name.split("."));
        return Array.isArray(l) ? l : [];
    }
    function path(id) {
        return id.split(".").map(x => /^\d+$/.test(x) ? Number(x) : x);
    }
    function isItem(id) {
        return id.indexOf("widgets.") === 0;
    }
    function isCopy(id) {
        return id.indexOf("copies.") === 0;
    }
    function canRemove(id) {
        return isItem(id) || isCopy(id);
    }
    function kindOf(id) {
        if (isCopy(id))
            return String(val(path(id).concat("type"), ""));
        if (isItem(id))
            return val(path(id).concat("type"), "image") === "video" ? "video" : "image";
        return id;
    }
    function nameOf(id) {
        if (!id)
            return "";
        if (isItem(id))
            return String(val(path(id).concat("source"), "widget")).split("/").pop();
        const k = kindOf(id);
        const n = ({
            clock: "Clock",
            player: "Player",
            lyrics: "Lyrics",
            visualizer: "Visualizer",
            parallax: "Wallpaper",
            cursor: "Cursor"
        })[k] || k;
        return isCopy(id) ? n + " " + (ids.filter(x => kindOf(x) === k).indexOf(id) + 1) : n;
    }
    function isOn(id) {
        if (id === "parallax")
            return true;
        if (isItem(id) && val(["widgets", "enabled"], true) === false)
            return false;
        const s = at(path(id));
        return !!s && typeof s === "object" && s.enabled !== false;
    }
    function setOn(id, on) {
        mark("");
        const l = [[path(id).concat("enabled"), on]];
        if (on && ["clock", "player", "lyrics"].indexOf(id) >= 0 && !at([id])) {
            const d = sizeDef(id), c = id !== "player";
            l.push([[id, "x"], Math.round(scrW / 2 - (c ? 0 : d[0] / 2))], [[id, "y"], Math.round(scrH / 2 - (c ? 0 : d[1] / 2))]);
            if (c)
                l.push([[id, "anchor"], "center"]);
        }
        if (isItem(id) && on && val(["widgets", "enabled"], true) === false) {
            l.push([["widgets", "enabled"], true]);
            ids.filter(x => isItem(x) && x !== id).forEach(x => l.push([path(x).concat("enabled"), false]));
        }
        put(l);
    }
    function addItem(obj) {
        const n = list("widgets.items").length, id = "widgets.items." + n;
        mark("");
        const undo = undoList;
        put([[["widgets", "items"], list("widgets.items").concat([obj])]]);
        if (val(["widgets", "enabled"], true) === false)
            setOn(id, true);
        undoList = undo;
        return id;
    }
    function copy(id) {
        const k = kindOf(id), item = isItem(id), to = item ? ["widgets", "items"] : ["copies"];
        const o = JSON.parse(JSON.stringify(at(path(id)) || {}));
        delete o._src;
        delete o.type;
        const c = Object.assign({
            type: k
        }, o);
        if (k === "visualizer") {
            if (styleOf(id) === "circle")
                c.circle = Object.assign({}, c.circle, {
                    x: num(path(id).concat("circle", "x"), scrW / 2) + 60,
                    y: num(path(id).concat("circle", "y"), scrH / 2) + 60
                });
            else
                c.bars = Object.assign({}, c.bars, {
                    offsetY: num(path(id).concat("bars", "offsetY"), 0) + (num(path(id).concat("bars", "offsetY"), 0) < -150 ? 100 : -100)
                });
        } else {
            c.x = (Number(c.x) || 0) + 40;
            c.y = (Number(c.y) || 0) + 40;
        }
        mark("");
        const l = list(to.join("."));
        put([[to, l.concat([c])]]);
        return to.concat(l.length).join(".");
    }
    function removeItem(id) {
        if (!canRemove(id))
            return false;
        const p = path(id), n = p.pop();
        mark("");
        put([[p, list(p.join(".")).filter((x, i) => i !== n)]]);
        return true;
    }

    function clicks(p) {
        const a = val(p.concat("onClick"), {});
        return typeof a === "string" || Array.isArray(a) ? {
            left: a
        } : a;
    }
    function clickText(p, k) {
        const a = clicks(p)[k];
        return a === undefined || a === null ? "" : typeof a === "string" ? a : JSON.stringify(a);
    }
    function setClick(p, k, text) {
        let v = text.trim();
        if (v[0] === "[") {
            try {
                v = JSON.parse(v);
            } catch (e) {
                error = "Click: " + e.message;
                return;
            }
        }
        error = "";
        const o = Object.assign({}, clicks(p));
        if (v === "")
            delete o[k];
        else
            o[k] = v;
        mark("");
        put([[p.concat("onClick"), Object.keys(o).length ? o : null]]);
    }

    readonly property var partNames: Params.partNames()
    function hasLook(p) {
        return ["player", "clock"].indexOf(kindOf(p.join("."))) >= 0;
    }
    function restyleClock(p, style) {
        const f = frame(p.join(".")), k = Params.clockSizes()[style], u = num(p.concat("font", "size"), 120);
        if (!k || style === val(p.concat("style"), "text"))
            return;
        const l = [[p.concat("style"), style]], mid = centered(p.join("."));
        if (f) {
            const fit = (c, size, full) => size >= full ? full / 2 : Math.max(size / 2, Math.min(full - size / 2, c));
            const w = k[0] * u, h = k[1] * u, cx = fit(f.x + f.w / 2, w, scrW), cy = fit(f.y + f.h / 2, h, scrH);
            l.push([p.concat("x"), Math.round(mid ? cx : cx - w / 2)], [p.concat("y"), Math.round(mid ? cy : cy - h / 2)]);
        }
        mark("");
        put(l);
    }
    function restyle(p, style) {
        if (kindOf(p.join(".")) === "clock") {
            restyleClock(p, style);
            return;
        }
        const size = Params.playerSizes()[style], old = val(p.concat("style"), "card");
        if (!size || style === old)
            return;
        const fit = (pos, was, now, full) => Math.round(Math.max(0, Math.min(full - now, pos + (was - now) / 2)));
        mark("");
        const x = fit(num(p.concat("x"), 0), num(p.concat("width"), 200), size[0], scrW);
        const y = fit(num(p.concat("y"), 0), num(p.concat("height"), 350), size[1], scrH);
        put([
            [p.concat("style"), style],
            [p.concat("x"), x],
            [p.concat("y"), y],
            [p.concat("width"), size[0]],
            [p.concat("height"), size[1]]
        ]);
    }
    function placePath(id) {
        const p = path(id);
        return p.concat("place", String(val(p.concat("style"), "card")));
    }
    function partAt(id, part) {
        const p = placePath(id);
        return {
            x: num(p.concat(part + "X"), 0),
            y: num(p.concat(part + "Y"), 0),
            size: num(p.concat(part + "Size"), 1)
        };
    }
    function setPart(id, part, v) {
        const p = placePath(id), l = [];
        if (v.x !== undefined)
            l.push([p.concat(part + "X"), Math.round(v.x), 0]);
        if (v.y !== undefined)
            l.push([p.concat(part + "Y"), Math.round(v.y), 0]);
        if (v.size !== undefined)
            l.push([p.concat(part + "Size"), Math.round(Math.max(0.1, Math.min(6, v.size)) * 100) / 100, 1]);
        put(l);
    }
    function resetParts(id) {
        if (at(placePath(id)) !== undefined) {
            mark("");
            put([[placePath(id), null]]);
        }
    }

    function layers() {
        return list("parallax.layers");
    }
    function setLayers(l) {
        mark("");
        put([[["parallax", "layers"], l]]);
    }
    function moveLayer(i, d) {
        const l = layers().slice(), x = l.splice(i, 1)[0];
        l.splice(i + d, 0, x);
        setLayers(l);
    }
    function removeLayer(i) {
        if (layers().length > 1)
            setLayers(layers().filter((x, j) => j !== i));
    }
    function addLayer(file) {
        setLayers(layers().concat([
            {
                file: file,
                crop: true
            }
        ]));
    }

    function styleOf(id) {
        return String(val(path(id).concat("style"), "bars"));
    }
    function centered(id) {
        return kindOf(id) !== "player" && val(path(id).concat("anchor"), "top-left") === "center";
    }
    function sizeDef(k) {
        return k === "player" ? [200, 350] : k === "lyrics" ? [1000, 400] : [0, 0];
    }

    function frame(id) {
        if (!cur || !geo || id === "parallax" || id === "cursor")
            return null;
        const p = path(id), k = kindOf(id), v = (key, d) => num(p.concat(key), d), g = geo.items[id];
        if (k === "visualizer") {
            const mh = v(["bars", "maxHeight"], 300), style = styleOf(id);
            if (style === "circle") {
                const s = 2 * (v(["circle", "radius"], 170) + mh * 1.1);
                return {
                    x: v(["circle", "x"], scrW / 2) - s / 2,
                    y: v(["circle", "y"], scrH / 2) - s / 2,
                    w: s,
                    h: s,
                    rot: 0
                };
            }
            const line = scrH + v(["bars", "offsetY"], 0);
            let h = mh, x = 0, w = scrW;
            if (style === "guitar") {
                h = Math.min(mh, v(["guitar", "barsHeight"], 200));
                x = v(["guitar", "left"], 0);
                w = Math.max(50, scrW - x - v(["guitar", "right"], 0));
            } else {
                x = Math.max(0, -v(["bars", "overflow"], 0));
                w = scrW - 2 * x;
            }
            return {
                x: x,
                y: line - h,
                w: w,
                h: val(p.concat("bars", "bidirectional"), false) === true ? 2 * h : h,
                rot: 0
            };
        }
        const sd = sizeDef(k);
        let w = v("width", sd[0]), h = v("height", sd[1]), scale = 1, rot = 0;
        if (k === "clock") {
            if (!g)
                return null;
            const z = v(["font", "size"], 120) / Math.max(1, g.size);
            w = g.w * z;
            h = g.h * z;
        } else if (isItem(id)) {
            scale = v("scale", 1);
            rot = v("rotation", 0);
            if (!(w > 0 && h > 0)) {
                if (!g)
                    return null;
                const known = g.natW > 0 && g.natH > 0, nw = known ? g.natW : 320, nh = known ? g.natH : 180;
                if (w > 0)
                    h = w * nh / nw;
                else if (h > 0)
                    w = h * nw / nh;
                else {
                    w = nw;
                    h = nh;
                }
            }
        }
        const c = centered(id), cx = v("x", 0) + (c ? 0 : w / 2), cy = v("y", 0) + (c ? 0 : h / 2);
        return {
            x: cx - w * scale / 2,
            y: cy - h * scale / 2,
            w: w * scale,
            h: h * scale,
            rot: rot
        };
    }

    function grab(id) {
        const p = path(id), k = kindOf(id), v = (key, d) => num(p.concat(key), d), sd = sizeDef(k);
        const o = {
            id: id,
            p: p,
            kind: k,
            style: k === "visualizer" ? styleOf(id) : "",
            f: frame(id)
        };
        o.x = v("x", 0);
        o.y = v("y", 0);
        o.width = v("width", sd[0]);
        o.height = v("height", sd[1]);
        o.scale = v("scale", 1);
        o.size = v(["font", "size"], 120);
        o.offsetY = v(["bars", "offsetY"], 0);
        o.maxHeight = v(["bars", "maxHeight"], 300);
        o.barsHeight = Math.min(o.maxHeight, v(["guitar", "barsHeight"], 200));
        o.cx = v(["circle", "x"], scrW / 2);
        o.cy = v(["circle", "y"], scrH / 2);
        o.radius = v(["circle", "radius"], 170);
        return o;
    }
    function canMoveX(id) {
        return kindOf(id) !== "visualizer" || styleOf(id) === "circle";
    }
    function move(s, dx, dy) {
        const p = s.p, r = Math.round;
        if (s.kind !== "visualizer")
            put([[p.concat("x"), r(s.x + dx)], [p.concat("y"), r(s.y + dy)]]);
        else if (s.style === "circle")
            put([[p.concat("circle", "x"), r(s.cx + dx)], [p.concat("circle", "y"), r(s.cy + dy)]]);
        else
            put([[p.concat("bars", "offsetY"), r(s.offsetY + dy)]]);
    }
    function resize(s, dx, dy) {
        const p = s.p, c = centered(s.id), lim = (v, m) => Math.max(m, Math.round(v));
        if (s.kind === "visualizer") {
            if (s.style === "circle")
                put([[p.concat("circle", "radius"), lim(s.radius + dx, 20)]]);
            else if (s.style === "guitar")
                put([[p.concat("guitar", "barsHeight"), Math.min(s.maxHeight, lim(s.barsHeight - dy, 20))]]);
            else
                put([[p.concat("bars", "maxHeight"), lim(s.maxHeight - dy, 20)]]);
        } else if (s.kind === "clock") {
            put([[p.concat("font", "size"), lim(s.size * (s.f.w + dx * (c ? 2 : 1)) / s.f.w, 8)]]);
        } else if (isItem(s.id)) {
            const a = -s.f.rot * Math.PI / 180, k = c ? 2 / s.scale : 2 / (1 + s.scale);
            const ux = (dx * Math.cos(a) - dy * Math.sin(a)) * k, uy = (dx * Math.sin(a) + dy * Math.cos(a)) * k;
            if (s.width > 0 && s.height > 0)
                put([[p.concat("width"), lim(s.width + ux, 10)], [p.concat("height"), lim(s.height + uy, 10)]]);
            else if (s.height > 0)
                put([[p.concat("height"), lim(s.height + uy, 10)]]);
            else
                put([[p.concat("width"), lim(s.f.w / s.scale + ux, 10)]]);
        } else {
            const k = c ? 2 : 1;
            put([[p.concat("width"), lim(s.width + dx * k, 60)], [p.concat("height"), lim(s.height + dy * k, 60)]]);
        }
    }

    component Src: FileView {
        blockLoading: true
        printErrors: false
    }
    readonly property string wdir: dir ? dir + "/wallpaper/" : ""
    Src {
        id: qClock
        path: st.wdir ? st.wdir + "clock/Clock.qml" : ""
    }
    Src {
        id: qPlayer
        path: st.wdir ? st.wdir + "player/Player.qml" : ""
    }
    Src {
        id: qLyrics
        path: st.wdir ? st.wdir + "lyrics/Lyrics.qml" : ""
    }
    Src {
        id: qVis
        path: st.wdir ? st.wdir + "visualizer/Visualizer.qml" : ""
    }
    Src {
        id: qStyles
        path: st.wdir ? st.wdir + "visualizer/VisStyles.qml" : ""
    }
    Src {
        id: qPar
        path: st.wdir ? st.wdir + "Parallax.qml" : ""
    }
    Src {
        id: qCur
        path: st.wdir ? st.wdir + "cursor/Cursor.qml" : ""
    }
    Src {
        id: qWid
        path: st.wdir ? st.wdir + "widgets/Widgets.qml" : ""
    }
    Src {
        id: qVid
        path: st.wdir ? st.wdir + "widgets/VideoWidget.qml" : ""
    }
    readonly property var defs: wdir ? Params.defaults({
        Clock: qClock.text(),
        Player: qPlayer.text(),
        Lyrics: qLyrics.text(),
        Visualizer: qVis.text(),
        VisStyles: qStyles.text(),
        Parallax: qPar.text(),
        Cursor: qCur.text(),
        Widgets: qWid.text(),
        VideoWidget: qVid.text()
    }, Scan.scanQml) : ({})
    readonly property var notes: {
        const out = {};
        if (!baseText)
            return out;
        Scan.rows(baseText, []).forEach(r => {
            if (r.path.length > 3 || r.path.some(x => typeof x === "number"))
                return;
            const k = r.path[0];
            (out[k] = out[k] || {})[r.path.slice(1).join(".")] = r.note;
        });
        return out;
    }
    function rows(id) {
        if (!id || !cur)
            return [];
        const k = kindOf(id);
        return Params.build(k, at(path(id)), defs[k] || {}, notes[k] || {}, scrW, scrH);
    }
    function layerRows() {
        return Params.build("layer", {}, {}, {}, 0, 0)[0].rows;
    }

    function save() {
        if (!pending)
            return true;
        try {
            const old = file.text();
            if (old !== baseText) {
                // edits in lists go by number, so the same list can't be changed in two places
                const now = Items.tag(Scan.parse(old).value);
                const list = (d, p) => p.reduce((o, k) => o && o[k], d) || [];
                const both = [["copies"], ["widgets", "items"], ["parallax", "layers"]].some(p => {
                    const was = list(base, p);
                    return !Items.same(was, list(now, p)) && !Items.same(was, list(cur, p));
                });
                if (both) {
                    stale = true;
                    throw new Error("settings.json was changed by another program. Reload drops your changes and takes the new file");
                }
            }
            const t = Items.diff(old, base, cur, []);
            const check = JSON.parse(conf.stripJsonc(t));
            if (old === baseText && !Items.same(Items.clean(Items.tag(check)), Items.clean(cur)))
                throw new Error("the check failed, the file is not changed");
            if (conf.get("behavior.backup", true) !== false && !kept) {
                kept = true;
                const dir = String(conf.get("behavior.backupDir", "~/.config/backups")).replace(/^~/, Quickshell.env("HOME"));
                const d = dir + "/deskedit_" + Qt.formatDateTime(new Date(), "yyyyMMdd_HHmmss");
                Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1" && printf %s "$2" > "$1/settings.json"', "sh", d, old]);
            }
            writeFailed = false;
            file.setText(t);
            if (writeFailed) {
                file.reload();
                throw new Error("can't write " + file.path);
            }
            take(t);
            error = "";
            return true;
        } catch (e) {
            error = "Not saved: " + e.message;
            return false;
        }
    }
}
