//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import "scan.js" as Scan
import "ui"

// ZaZe0_NotO, tired of commas
ShellRoot {
    FloatingWindow {
        id: win
        title: "JSON editor"
        implicitWidth: 1120
        implicitHeight: 760
        surfaceFormat.opaque: false
        color: alpha(cfg.background, cfg.opacity)

        readonly property string home: Quickshell.env("HOME")
        property var cfg: ({ background: "#0f2236", surface: "#1b3550", text: "#f3ece6", subtext: "#9fb3c4",
                             accent: "#f2b48c", accent2: "#5ec4d8", onAccent: "#2a1a12", opacity: 0.9,
                             font: "JetBrainsMono Nerd Font", fontSize: 13, radius: 14, maxWidth: 920,
                             startFile: "", last: "", autosave: true, backup: true, backupDir: "",
                             scanQml: true, editor: "xdg-open", hide: [] })
        readonly property color cText: cfg.text
        readonly property color cSub: cfg.subtext
        readonly property color cCard: alpha(cfg.surface, 0.75)
        readonly property color cAcc: cfg.accent
        readonly property color cAcc2: cfg.accent2
        readonly property color cOn: cfg.onAccent
        readonly property int fs: cfg.fontSize

        property bool started: false
        property var files: []
        property string file: ""
        property string section: ""
        property string status: ""
        property bool bad: false
        property bool sure: false
        property bool writeFailed: false
        // quickshell keeps running without windows, so leave by hand
        onClosed: { drop(); if (cfg.autosave) save(); Qt.quit(); }
        property var menu: null

        // edits are not on disk yet, saved are
        property var all: []
        property var byId: ({})
        property var qml: []
        property var edits: ({})
        property var saved: ({})
        property var orig: ({})
        property var undoList: []
        property var redoList: []
        property var folded: ({})
        property var kept: ({})
        property bool extra: false
        property string written: ""
        readonly property int pending: Object.keys(edits).length
        readonly property var sections: {
            const s = [];
            all.forEach(r => { const n = sec(r); if ((r.inFile || extra) && s.indexOf(n) < 0) s.push(n); });
            return s;
        }
        readonly property var items: build(all, section, search.text.trim().toLowerCase(), extra, folded)
        onItemsChanged: refresh()

        function alpha(c, a) { const q = Qt.color(c); return Qt.rgba(q.r, q.g, q.b, q.a * a); }
        function same(a, b) { return JSON.stringify(a) === JSON.stringify(b); }
        function say(t, isBad) { status = t; bad = isBad === true; }
        function drop() { root.forceActiveFocus(); }
        function sec(r) { return r.path.length > 1 ? String(r.path[0]) : "general"; }
        function short(p) { return p.replace(home, "~"); }
        function nameOf(p) {
            const a = p.split("/"), dir = a[a.length - 2] || "", base = a[a.length - 1].replace(/\.jsonc?$/, "");
            const twins = files.filter(f => f.split("/").slice(-2)[0] === dir).length > 1;
            return twins ? dir + " · " + base : dir;
        }

        function base(id) { return saved.hasOwnProperty(id) ? saved[id] : (byId[id] ? byId[id].value : undefined); }
        function val(r) { return edits[r.id] ? edits[r.id].v : (saved.hasOwnProperty(r.id) ? saved[r.id] : r.value); }
        function changed(r) { return orig.hasOwnProperty(r.id) && !same(val(r), orig[r.id]); }

        function build(all, section, q, extra, folded) {
            const out = [], order = [], map = {};
            let hidden = 0;
            all.forEach(r => {
                if (q) { if ((r.id + " " + r.note + " " + r.gnote).toLowerCase().indexOf(q) < 0) return; }
                else {
                    if (sec(r) !== section) return;
                    if (!r.inFile && !extra) { hidden++; return; }
                }
                const g = r.path.slice(0, -1).join(" › ");
                if (!map[g]) { map[g] = []; order.push(g); }
                map[g].push(r);
            });
            order.forEach(g => {
                const rows = map[g], deep = rows[0].path.length > 2;
                const sw = !q && deep ? rows.find(r => r.path[r.path.length - 1] === "enabled" && typeof r.value === "boolean") || null : null;
                const body = rows.filter(r => r !== sw);
                const title = q ? (g || sec(rows[0])) : rows[0].path.slice(1, -1).join(" › ");
                const open = q !== "" || !folded[g];
                if (title) {
                    const isNum = typeof rows[0].path[rows[0].path.length - 2] === "number";
                    const hint = isNum ? rows.find(r => typeof r.value === "string" && r.value) : null;
                    out.push({ head: true, title: title, note: hint ? hint.value.split("/").pop() : rows[0].gnote,
                               sw: sw, fold: g, open: open, tail: !open || !body.length });
                }
                if (open) body.forEach((r, i) => out.push({ row: r, first: i === 0 && !title, tail: i === body.length - 1, sw: sw }));
            });
            if (hidden) out.push({ more: hidden, tail: true });
            return out;
        }
        function refresh() {
            const y = list.contentY;
            list.model = items;
            list.forceLayout();
            list.contentY = Math.max(0, Math.min(y, list.contentHeight - list.height));
        }
        function fold(g) { const f = Object.assign({}, folded); f[g] = !f[g]; folded = f; }
        function go(name) { drop(); search.clear(); section = name; list.positionViewAtBeginning(); }

        function open(p) {
            drop();
            p = p.trim().replace(/^~/, home);
            if (!p || p === file) return;
            if (pending && !sure) { sure = true; say("Unsaved changes. Click again to drop them", true); return; }
            sure = false;
            qml = []; all = []; byId = {}; edits = {}; saved = {}; orig = {}; undoList = []; redoList = [];
            folded = {}; section = ""; written = ""; extra = false; say(""); search.clear();
            file = p;
            if (files.indexOf(p) < 0) files = files.concat(p);
            setCfg("last", p);
        }
        function rebuild() {
            try {
                written = "";
                all = Scan.rows(json.text(), qml);
                const m = {}, o = Object.assign({}, orig);
                all.forEach(r => { m[r.id] = r; if (!o.hasOwnProperty(r.id)) o[r.id] = r.value; });
                byId = m; orig = o; saved = {};
                if (sections.indexOf(section) < 0) section = sections[0] || "";
                if (bad) say("");
            } catch (e) { all = []; say("Error in the file: " + e.message, true); }
        }

        function rawOf(r) { try { return Scan.raw(json.text(), r.path); } catch (e) { return ""; } }
        function put(r, v, raw) {
            const e = Object.assign({}, edits);
            if (same(v, base(r.id))) delete e[r.id];
            else e[r.id] = { path: r.path, v: v, raw: raw || "" };
            edits = e;
            sure = false;
            if (bad) say("");
            if (cfg.autosave) autosave.restart();
        }
        function change(r, v) {
            const old = val(r), now = Date.now(), h = undoList[undoList.length - 1];
            if (same(old, v)) return;
            // dragging a slider is one step, not a hundred
            if (h && h.r.id === r.id && now - h.t < 700) h.t = now;
            else undoList = undoList.concat({ r: r, v: old, t: now, raw: rawOf(r) });
            redoList = [];
            put(r, v);
        }
        function undo() {
            drop();
            if (!undoList.length) return;
            const h = undoList[undoList.length - 1];
            undoList = undoList.slice(0, -1);
            redoList = redoList.concat({ r: h.r, v: val(h.r), t: 0, raw: rawOf(h.r) });
            put(h.r, h.v, h.raw);
            say("Undone: " + h.r.id);
        }
        function redo() {
            drop();
            if (!redoList.length) return;
            const h = redoList[redoList.length - 1];
            redoList = redoList.slice(0, -1);
            undoList = undoList.concat({ r: h.r, v: val(h.r), t: 0, raw: rawOf(h.r) });
            put(h.r, h.v, h.raw);
            say("Redone: " + h.r.id);
        }
        function save() {
            if (!pending) return;
            try {
                const old = json.text();
                let t = old;
                for (const id in edits) {
                    const e = edits[id];
                    if (e.raw && same(Scan.parse(e.raw).value, e.v)) t = Scan.putRaw(t, e.path, e.raw);
                    else t = Scan.set(t, e.path, e.v);
                }
                Scan.parse(t);
                if (cfg.backup) keep(old);
                written = t;
                writeFailed = false;
                json.setText(t);
                if (writeFailed) {
                    written = "";
                    json.reload();
                    throw new Error("can't write " + file);
                }
                const s = Object.assign({}, saved);
                for (const id in edits) s[id] = edits[id].v;
                saved = s;
                edits = {};
                say("Saved");
            } catch (e) { say("Not saved: " + e.message, true); }
        }
        // one copy per file, from before the first change
        readonly property string stamp: Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss")
        function keep(text) {
            if (kept[file]) return;
            kept[file] = true;
            const dir = String(cfg.backupDir || "").replace(/^~/, home);
            const to = dir ? dir + "/jsonedit_" + stamp + "/" + file.split("/").slice(-2).join("/") : file + ".bak";
            Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf %s "$2" > "$1"', "sh", to, text]);
        }
        function setCfg(k, v) {
            if (same(cfg[k], v)) return;
            const c = Object.assign({}, cfg); c[k] = v; cfg = c;
            try { conf.setText(Scan.set(conf.text(), [k], v)); }
            catch (e) { console.warn("config.json:", e.message); }
        }
        function pick(r) {
            picker.row = r;
            const v = String(val(r));
            picker.selectedColor = /^#/.test(v) ? v : "#ffffff";
            picker.open();
        }

        FileView {
            id: conf
            path: Quickshell.shellPath("config.json")
            blockLoading: true
            blockWrites: true
            watchChanges: true
            onFileChanged: reload()
            onLoaded: {
                try { win.cfg = Object.assign({}, win.cfg, Scan.parse(text()).value); }
                catch (e) { win.say("config.json: " + e.message, true); }
                if (!win.started) { win.started = true; finder.running = true; }
            }
        }
        FileView {
            id: json
            path: win.file
            blockLoading: true
            blockWrites: true
            watchChanges: true
            onFileChanged: reload()
            onLoaded: {
                if (win.all.length && win.written !== "" && text() === win.written) return;
                win.rebuild();
                if (win.cfg.scanQml && !scan.running) scan.running = true;
            }
            onLoadFailed: if (win.file) win.say("Can't read " + win.file, true)
            onSaveFailed: { win.writeFailed = true; win.say("Can't write " + win.file, true); }
        }
        // every module next to this one
        Process {
            id: finder
            command: ["sh", "-c", 'cd "$1/.." && for f in */*.json; do [ -f "$f" ] && [ "$(wc -c < "$f")" -lt 200000 ] && printf "%s/%s\\n" "$PWD" "$f"; done', "sh", Quickshell.shellPath("")]
            stdout: StdioCollector {
                onStreamFinished: {
                    const hide = win.cfg.hide || [];
                    win.files = text.split("\n").filter(f => f && hide.indexOf(f.split("/").pop()) < 0);
                    const p = Quickshell.env("JSONEDIT_FILE") || win.cfg.startFile || win.cfg.last;
                    win.open(p && (win.files.indexOf(p) >= 0 || p !== win.cfg.last) ? p : (win.files[0] || ""));
                }
            }
        }
        Process {
            id: scan
            command: ["sh", "-c", "for f in \"$1\"/*.qml \"$1\"/*/*.qml \"$1\"/*/*/*.qml; do [ -f \"$f\" ] || continue; printf '\\001%s\\n' \"${f##*/}\"; cat \"$f\"; done", "sh", win.file.replace(/\/[^\/]*$/, "") || "."]
            stdout: StdioCollector {
                onStreamFinished: {
                    let found = [], top = {};
                    try { top = Scan.parse(json.text()).value; } catch (e) { return; }
                    text.split("\u0001").slice(1).forEach(src => {
                        const arrow = /(\w+\.json)\s*->\s*(\w+)/.exec(src);
                        const name = arrow ? arrow[2] : src.split("\n")[0].replace(".qml", "").toLowerCase();
                        const mine = arrow && win.file.endsWith("/" + arrow[1]);
                        if (mine || top[name] !== undefined) found = found.concat(Scan.scanQml(src, name));
                    });
                    if (!found.length) return;
                    win.qml = found;
                    win.rebuild();
                }
            }
        }
        Timer { id: autosave; interval: 250; onTriggered: win.save() }
        Shortcut { sequence: "Ctrl+S"; onActivated: { win.drop(); win.save(); } }
        Shortcut { sequence: "Ctrl+O"; onActivated: chooser.open() }
        Shortcut { sequence: "Ctrl+F"; onActivated: { search.forceActiveFocus(); search.selectAll(); } }
        Shortcut { sequence: "Ctrl+Z"; onActivated: win.undo() }
        Shortcut { sequences: ["Ctrl+Shift+Z", "Ctrl+Y"]; onActivated: win.redo() }
        Shortcut { sequence: "Escape"; onActivated: { if (win.menu) win.menu.close(); else { search.clear(); win.drop(); } } }

        Item {
            id: root
            anchors.fill: parent
            focus: true

            MouseArea { anchors.fill: parent; onPressed: win.drop() }

            // ===== modules =====
            Rectangle {
                id: side
                anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 14 }
                width: 230
                radius: win.cfg.radius
                color: win.alpha(win.cfg.surface, 0.45)

                Flickable {
                    anchors { fill: parent; margins: 8; bottomMargin: other.height + 16 }
                    contentHeight: nav.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: nav
                        width: parent.width
                        spacing: 2

                        Repeater {
                            model: win.files
                            Column {
                                id: mod
                                required property string modelData
                                readonly property bool here: modelData === win.file
                                width: nav.width
                                spacing: 2
                                bottomPadding: here ? 8 : 0

                                NavItem {
                                    ed: win
                                    width: parent.width
                                    label: win.nameOf(mod.modelData)
                                    strong: mod.here
                                    onClicked: win.open(mod.modelData)
                                }
                                Repeater {
                                    model: mod.here ? win.sections : []
                                    NavItem {
                                        required property string modelData
                                        ed: win
                                        x: 14
                                        width: mod.width - 14
                                        label: modelData
                                        on: modelData === win.section && search.text === ""
                                        count: win.all.filter(r => (r.inFile || win.extra) && win.sec(r) === modelData).length
                                        onClicked: win.go(modelData)
                                    }
                                }
                            }
                        }
                    }
                }
                Btn {
                    id: other
                    ed: win
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 8 }
                    text: "Another file…"
                    onClicked: chooser.open()
                }
            }

            // ===== header =====
            Item {
                id: top
                anchors { left: side.right; right: parent.right; top: parent.top; margins: 14 }
                height: 40

                Column {
                    anchors { left: parent.left; right: tools.left; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    Text {
                        width: parent.width; elide: Text.ElideRight
                        text: search.text ? "Search" : (win.file ? win.nameOf(win.file) + "  ›  " + win.section : "")
                        color: win.cText; font.family: win.cfg.font; font.pixelSize: win.fs + 5; font.bold: true
                    }
                    Text {
                        width: parent.width; elide: Text.ElideMiddle
                        text: win.short(win.file)
                        color: win.cSub; font.family: win.cfg.font; font.pixelSize: win.fs - 2
                    }
                }
                Row {
                    id: tools
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 6
                    Input {
                        id: search
                        ed: win
                        width: 210
                        placeholderText: "Search  Ctrl+F"
                    }
                    Btn { ed: win; text: "↶"; tip: "Undo  Ctrl+Z"; enabled: win.undoList.length > 0; onClicked: win.undo() }
                    Btn { ed: win; text: "↷"; tip: "Redo  Ctrl+Shift+Z"; enabled: win.redoList.length > 0; onClicked: win.redo() }
                    Btn {
                        ed: win; text: "{ }"; tip: "Open as text"; enabled: win.file !== ""
                        onClicked: Quickshell.execDetached(["sh", "-c", win.cfg.editor + ' "$1"', "sh", win.file])
                    }
                }
            }

            // ===== parameters =====
            ListView {
                id: list
                anchors { top: top.bottom; bottom: foot.top; topMargin: 12; bottomMargin: 10; horizontalCenter: top.horizontalCenter }
                width: Math.min(top.width, win.cfg.maxWidth)
                clip: true
                cacheBuffer: 1500
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {
                    id: bar
                    contentItem: Rectangle { implicitWidth: 5; radius: 3; color: win.alpha(win.cfg.accent, bar.pressed ? 0.9 : 0.45); visible: bar.size < 1 }
                }
                delegate: Item {
                    id: cell
                    required property var modelData
                    width: list.width
                    height: ld.height + (modelData.tail ? 10 : 0)
                    Loader {
                        id: ld
                        width: parent.width - 12
                        sourceComponent: cell.modelData.head ? headC : (cell.modelData.row ? rowC : moreC)
                    }
                    Component { id: headC; GroupHead { ed: win; item: cell.modelData } }
                    Component { id: rowC; ParamRow { ed: win; item: cell.modelData } }
                    Component {
                        id: moreC
                        Btn {
                            ed: win
                            text: "Show " + cell.modelData.more + " more: not in the file, defaults are used"
                            onClicked: win.extra = true
                        }
                    }
                }
            }
            Text {
                anchors.centerIn: list
                visible: list.count === 0 && !win.bad
                text: search.text ? "Nothing found" : ""
                color: win.cSub; font.family: win.cfg.font; font.pixelSize: win.fs
            }

            // ===== footer =====
            Item {
                id: foot
                anchors { left: side.right; right: parent.right; bottom: parent.bottom; margins: 14 }
                height: 32
                Text {
                    anchors { left: parent.left; right: acts.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    elide: Text.ElideRight
                    text: win.status
                    color: win.bad ? "#f38ba8" : win.cAcc2
                    font.family: win.cfg.font; font.pixelSize: win.fs - 1
                }
                Row {
                    id: acts
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 10
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Save right away"
                        color: win.cSub; font.family: win.cfg.font; font.pixelSize: win.fs - 1
                    }
                    Toggle {
                        ed: win
                        anchors.verticalCenter: parent.verticalCenter
                        on: win.cfg.autosave
                        onToggled: v => { win.setCfg("autosave", v); if (v) win.save(); }
                    }
                    Btn {
                        ed: win
                        visible: !win.cfg.autosave
                        primary: true
                        enabled: win.pending > 0
                        text: "Save" + (win.pending ? " (" + win.pending + ")" : "")
                        onClicked: win.save()
                    }
                }
            }
        }

        FileDialog {
            id: chooser
            title: "Choose a JSON file"
            currentFolder: "file://" + win.home + "/.config"
            nameFilters: ["JSON (*.json *.jsonc)", "All files (*)"]
            onAccepted: win.open(decodeURIComponent(String(selectedFile)).replace(/^file:\/\//, ""))
        }
        ColorDialog {
            id: picker
            property var row
            options: ColorDialog.ShowAlphaChannel
            onAccepted: win.change(row, String(selectedColor))
        }
    }
}
