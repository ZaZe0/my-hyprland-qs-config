import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import "wallpaper"
import "wallpaper/clock"
import "wallpaper/cursor"
import "wallpaper/lyrics"
import "wallpaper/player"
import "wallpaper/visualizer"
import "wallpaper/widgets"

ShellRoot {
    id: shell

    FileView {
        id: settingsFile
        path: Quickshell.shellPath("settings.json")
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onLoadFailed: err => console.warn("settings.json: can't read the file:", err)
    }

    property var lastGoodCfg: ({})
    readonly property var fileCfg: {
        const parsed = shell.parseJsonc(settingsFile.text());
        return parsed !== null ? parsed : shell.lastGoodCfg;
    }
    onFileCfgChanged: lastGoodCfg = fileCfg
    readonly property var cfg: editing ? draft : fileCfg

    property bool editing: false
    property var draft: ({})
    property string draftText: ""
    readonly property bool still: editing && draft._live !== true
    function stopEditing() {
        editing = false;
        draftText = "";
    }
    Timer {
        id: editWatch
        interval: 5000
        onTriggered: shell.stopEditing()
    }
    IpcHandler {
        target: "deskedit"
        function preview(screen: string, draft: string): string {
            editWatch.restart();
            if (draft !== shell.draftText) {
                shell.draft = JSON.parse(draft);
                shell.draftText = draft;
            }
            shell.editing = true;
            const all = walls.instances;
            const w = all.find(x => x.modelData.name === screen) || all[0];
            return JSON.stringify(w.editGeometry());
        }
        function end(): void {
            editWatch.stop();
            shell.stopEditing();
        }
    }

    function parseJsonc(text) {
        const s = String(text || "");
        if (s.trim() === "")
            return null;

        let a = "";
        for (let i = 0; i < s.length; i++) {
            const c = s[i];
            if (c === '"') {
                let j = i + 1;
                while (j < s.length && s[j] !== '"')
                    j += (s[j] === "\\") ? 2 : 1;
                a += s.slice(i, j + 1);
                i = j;
            } else if (c === "/" && s[i + 1] === "/") {
                while (i + 1 < s.length && s[i + 1] !== "\n")
                    i++;
            } else if (c === "/" && s[i + 1] === "*") {
                const e = s.indexOf("*/", i + 2);
                i = e < 0 ? s.length : e + 1;
            } else {
                a += c;
            }
        }

        let b = "";
        for (let i = 0; i < a.length; i++) {
            const c = a[i];
            if (c === '"') {
                let j = i + 1;
                while (j < a.length && a[j] !== '"')
                    j += (a[j] === "\\") ? 2 : 1;
                b += a.slice(i, j + 1);
                i = j;
            } else if (c === ",") {
                let j = i + 1;
                while (j < a.length && /\s/.test(a[j]))
                    j++;
                if (a[j] !== "}" && a[j] !== "]")
                    b += c;
            } else {
                b += c;
            }
        }

        try {
            const obj = JSON.parse(b);
            if (obj === null || typeof obj !== "object" || Array.isArray(obj)) {
                console.warn("settings.json: should be an object { ... }");
                return null;
            }
            return obj;
        } catch (e) {
            console.warn("settings.json: broken JSON, keeping the old settings:", e.message || e);
            return null;
        }
    }

    readonly property var copies: Array.isArray(cfg.copies) ? cfg.copies : []
    function section(name) {
        const s = name.startsWith("copies.") ? copies[Number(name.slice(7))] : cfg[name];
        return (s !== null && typeof s === "object" && !Array.isArray(s)) ? s : ({});
    }
    function isOn(name) {
        const s = cfg[name];
        return s !== null && typeof s === "object" && s.enabled !== false;
    }

    function keysOf(type, par) {
        const out = isOn(type) && par.here(cfg[type]) ? [type] : [];
        copies.forEach((c, i) => {
            if (c && c.type === type && c.enabled !== false && par.here(c))
                out.push("copies." + i);
        });
        return out.join(",");
    }

    property real cursorX: 0
    property real cursorY: 0
    readonly property int cursorPollMs: Math.max(5, Number(section("parallax").pollMs) || 33)

    // no reason to ask where the cursor is when nothing moves
    readonly property bool needsCursor: {
        const p = section("parallax");
        const moves = p.strength !== 0 && Array.isArray(p.layers) && p.layers.length > 0;
        return moves || isOn("cursor");
    }
    // a new pollMs needs a new process, the timer below starts it
    onCursorPollMsChanged: if (cursorPoll.processId)
        cursorPoll.running = false

    Process {
        id: cursorPoll
        running: shell.needsCursor
        command: ["sh", "-c", 'while hyprctl cursorpos; do sleep "$1"; done', "sh", String(shell.cursorPollMs / 1000)]
        stdout: SplitParser {
            onRead: line => {
                const p = line.split(",");
                if (p.length < 2)
                    return;
                const x = parseFloat(p[0]);
                const y = parseFloat(p[1]);
                if (isFinite(x) && isFinite(y)) {
                    shell.cursorX = x;
                    shell.cursorY = y;
                }
            }
        }
        onRunningChanged: if (!running)
            cursorRestart.restart()
    }
    Timer {
        id: cursorRestart
        interval: 2000
        onTriggered: cursorPoll.running = Qt.binding(() => shell.needsCursor)
    }

    Variants {
        id: walls
        model: Quickshell.screens

        PanelWindow {
            id: panel
            required property var modelData
            screen: modelData

            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "parallax-wallpaper"
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "black"

            function editGeometry() {
                const out = {
                    w: width,
                    h: height,
                    items: {}
                };
                const list = widgetsMod.itemAt(0);
                for (let i = 0; i < clockMod.count; i++) {
                    const c = clockMod.itemAt(i);
                    if (c)
                        out.items[c.modelData] = {
                            w: c.width,
                            h: c.height,
                            size: c.fontOpt("size", 120)
                        };
                }
                for (let i = 0; i < playerMod.count; i++) {
                    const p = playerMod.itemAt(i);
                    if (p)
                        out.items[p.modelData] = {
                            parts: p.parts()
                        };
                }
                for (let i = 0; list && i < list.count; i++) {
                    const w = list.itemAt(i);
                    if (w)
                        out.items["widgets.items." + i] = {
                            natW: w.natW,
                            natH: w.natH
                        };
                }
                return out;
            }

            Parallax {
                id: par
                cfg: shell.section("parallax")
                win: panel
                still: shell.still
                everywhere: shell.editing
                cx: shell.still ? panel.screen.x + panel.screen.width / 2 : shell.cursorX
                cy: shell.still ? panel.screen.y + panel.screen.height / 2 : shell.cursorY

                ModuleLoader {
                    keys: shell.keysOf("visualizer", par)
                    delegate: Visualizer {
                        required property string modelData
                        cfg: shell.section(modelData)
                        parallax: par
                        slot: modelData.replace(/^visualizer$/, "").replace("copies.", "_")
                    }
                }

                ModuleLoader {
                    id: clockMod
                    keys: shell.keysOf("clock", par)
                    delegate: Clock {
                        required property string modelData
                        cfg: shell.section(modelData)
                        parallax: par
                    }
                }

                ModuleLoader {
                    id: playerMod
                    keys: shell.keysOf("player", par)
                    delegate: Player {
                        required property string modelData
                        cfg: shell.section(modelData)
                        parallax: par
                        demo: shell.editing
                        showAll: shell.editing && shell.draft._parts === true
                    }
                }

                ModuleLoader {
                    keys: shell.keysOf("lyrics", par)
                    delegate: Lyrics {
                        required property string modelData
                        cfg: shell.section(modelData)
                        parallax: par
                    }
                }

                ModuleLoader {
                    id: widgetsMod
                    isOn: shell.isOn("widgets") && par.here(shell.section("widgets"))
                    delegate: Widgets {
                        cfg: shell.section("widgets")
                        parallax: par
                    }
                }

                ModuleLoader {
                    isOn: shell.isOn("cursor") && par.here(shell.section("cursor"))
                    delegate: Cursor {
                        cfg: shell.section("cursor")
                        parallax: par
                    }
                }
            }
        }
    }
}
