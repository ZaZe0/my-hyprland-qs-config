import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

// ZaZe0_NotO
PanelWindow {
    id: win

    property string selected: ""
    property var guides: []
    property bool sure: false
    property bool leaving: false
    property bool adding: false
    property int backTo: 0
    property string note: ""
    // the wallpaper card is open: let the layers move, so you see the style you pick
    readonly property bool live: selected === "parallax"
    readonly property string wallDir: String(theme.get("wallpaper", "~/.config/quickshell/wallpaper_parallax")).replace(/^~/, Quickshell.env("HOME"))

    Config {
        id: theme
    }
    Store {
        id: db
        conf: theme
        dir: win.wallDir
        geo: link.geo
    }
    Link {
        id: link
        dir: win.wallDir
        screenName: win.screen ? win.screen.name : ""
        draft: {
            if (!db.draft || !(win.live || win.parts))
                return db.draft;
            // a mark for the wallpaper: keep the layers moving, or show all parts of the player
            return db.draft.slice(0, -1) + (win.live ? ',"_live":true}' : ',"_parts":true}');
        }
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "deskedit"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    function goTo(ws) {
        Quickshell.execDetached(["sh", "-c", 'hyprctl dispatch "hl.dsp.focus({ workspace = \\"$1\\" })" | grep -qx ok || hyprctl dispatch workspace "$1"', "sh", String(ws)]);
    }
    Process {
        running: true
        command: ["hyprctl", "activeworkspace", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (theme.get("behavior.emptyWorkspace", true) === false)
                    return;
                try {
                    const w = JSON.parse(text);
                    if (w.windows > 0) {
                        win.backTo = w.id;
                        win.goTo("empty");
                    }
                } catch (e) {
                    console.warn("[deskedit] hyprctl: " + e);
                }
            }
        }
    }

    function select(id) {
        keys.forceActiveFocus();
        selected = id;
        sure = false;
    }
    property int layerAt: -1

    property bool parts: false
    property string part: ""
    readonly property var partBoxes: parts && link.geo && link.geo.items[selected] && link.geo.items[selected].parts || ({})
    readonly property string partKey: Object.keys(partBoxes).join(",")
    onSelectedChanged: {
        parts = false;
        part = "";
    }
    function pickPart(p) {
        keys.forceActiveFocus();
        part = p;
        sure = false;
    }
    function askFile(mode, index) {
        keys.forceActiveFocus();
        picker.mode = mode;
        layerAt = index;
        adding = true;
    }
    function short(file) {
        const home = Quickshell.env("HOME");
        if (file.indexOf(wallDir + "/") === 0)
            return "." + file.slice(wallDir.length);
        return file.indexOf(home + "/") === 0 ? "~" + file.slice(home.length) : file;
    }
    function gotFile(file) {
        const m = picker.mode, src = short(file);
        if (m === "widget") {
            addWidget(file);
            return;
        }
        adding = false;
        if (m === "layer")
            db.addLayer(src);
        else if (m === "folder")
            db.setLayers([
                {
                    file: src,
                    crop: true
                }
            ]);
        else {
            db.mark("");
            if (m === "layerFile")
                db.put([[["parallax", "layers", layerAt, "file"], src]]);
            else {
                const p = db.path(selected);
                db.put([[p.concat("type"), picker.isVideo(file) ? "video" : "image"], [p.concat("source"), src]]);
            }
        }
    }
    function copySelected() {
        const k = db.kindOf(selected);
        select(db.copy(selected));
        note = "Copied" + (k === "visualizer" ? ". Every visualizer is one more cava process" : "");
    }
    function addWidget(file) {
        adding = false;
        const size = Math.round(theme.num("add.size", 300)), src = short(file);
        const top = Math.max(0, db.layers().length - 1);
        const layer = theme.num("add.layer", -1);
        const o = {
            type: picker.isVideo(file) ? "video" : "image",
            source: src,
            x: Math.round(db.scrW / 2),
            y: Math.round(db.scrH / 2)
        };
        if (o.type === "video")
            o.width = size;
        else
            o.height = size;
        o.anchor = "center";
        o.afterLayer = layer < 0 ? top : layer;
        if (o.type === "video") {
            o.muted = true;
            o.loop = true;
            o.controls = true;
        }
        select(db.addItem(o));
        note = "Added. Drag it where you want";
    }
    function removeSelected() {
        if (!selected)
            return;
        const name = db.nameOf(selected);
        if (db.removeItem(selected)) {
            select("");
            note = name + " deleted, Ctrl+Z brings it back";
        } else
            note = selected === "parallax" ? "The wallpaper can't be deleted, only its layers can be replaced" : name + ": the last one can't be deleted, turn it off instead";
    }
    function save() {
        keys.forceActiveFocus();
        if (!db.pending) {
            note = "Nothing to save";
            return;
        }
        if (!db.save())
            return;
        note = "Saved";
        sure = false;
        if (theme.get("behavior.closeOnSave", false) === true)
            leave();
    }
    function leave() {
        if (leaving)
            return;
        keys.forceActiveFocus();
        if (db.pending && !sure) {
            sure = true;
            note = "Unsaved changes. Once more to leave without them";
            return;
        }
        leaving = true;
        leaveTimer.start();
    }
    Timer {
        id: leaveTimer
        interval: 350
        onTriggered: {
            link.stopped = true;
            Quickshell.execDetached(["qs", "-p", win.wallDir + "/shell.qml", "ipc", "call", "deskedit", "end"]);
            if (win.backTo)
                win.goTo(win.backTo);
            quitTimer.start();
        }
    }
    Timer {
        id: quitTimer
        interval: 150
        onTriggered: Qt.quit()
    }
    Connections {
        target: db
        function onCurChanged() {
            win.sure = false;
            if (db.pending)
                win.note = "";
        }
        function onIdsChanged() {
            if (win.selected && db.allIds.indexOf(win.selected) < 0)
                win.selected = "";
        }
    }

    function clearGuides() {
        guides = [];
    }
    function snap(s, dx, dy) {
        if (theme.get("behavior.snap", true) === false || !s.f)
            return {
                dx: dx,
                dy: dy
            };
        const lim = theme.num("behavior.snapDistance", 10), g = [];
        const others = db.ids.filter(i => i !== s.id && db.kindOf(i) !== "visualizer" && db.isOn(i)).map(i => db.frame(i)).filter(f => f);
        function axis(pos, size, delta, full, key, len) {
            const to = [0, full / 2, full];
            others.forEach(o => to.push(o[key], o[key] + o[len] / 2, o[key] + o[len]));
            let best = lim + 1, res = delta, at = 0;
            to.forEach(t => [0, size / 2, size].forEach(e => {
                const d = t - (pos + delta + e);
                if (Math.abs(d) < best) {
                    best = Math.abs(d);
                    res = delta + d;
                    at = t;
                }
            }));
            if (best <= lim) {
                g.push({
                    v: key === "x",
                    at: at
                });
                return res;
            }
            return delta;
        }
        const r = {
            dx: db.canMoveX(s.id) ? axis(s.f.x, s.f.w, dx, db.scrW, "x", "w") : 0,
            dy: axis(s.f.y, s.f.h, dy, db.scrH, "y", "h")
        };
        guides = g;
        return r;
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, theme.num("panel.dim", 0.15))
    }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onPressed: ev => {
            const ctrl = ev.modifiers & Qt.ControlModifier, k = ev.key, sc = ev.nativeScanCode;
            const big = ev.modifiers & Qt.ShiftModifier;
            const n = big ? theme.num("behavior.bigStep", 10) : theme.num("behavior.step", 1);
            const dir = ({
                [Qt.Key_Left]: [-1, 0],
                [Qt.Key_Right]: [1, 0],
                [Qt.Key_Up]: [0, -1],
                [Qt.Key_Down]: [0, 1]
            })[k];
            if (!keys.activeFocus && !ctrl) {
                ev.accepted = false;
                return;
            }
            ev.accepted = true;
            // scan codes, so Ctrl+Z works in any layout
            if (ctrl && (k === Qt.Key_Z || sc === 52)) {
                if (ev.modifiers & Qt.ShiftModifier)
                    db.redo();
                else
                    db.undo();
            } else if (ctrl && (k === Qt.Key_Y || sc === 29))
                db.redo();
            else if (ctrl && (k === Qt.Key_S || sc === 39))
                win.save();
            else if (k === Qt.Key_Escape) {
                if (win.adding)
                    win.adding = false;
                else if (win.parts) {
                    win.parts = false;
                    win.part = "";
                } else
                    win.leave();
            } else if (k === Qt.Key_Delete) {
                if (!win.parts)
                    win.removeSelected();
            } else if (k === Qt.Key_Tab || k === Qt.Key_Backtab) {
                const l = db.allIds;
                if (l.length)
                    win.select(l[(l.indexOf(win.selected) + (k === Qt.Key_Tab ? 1 : l.length - 1) + l.length) % l.length]);
            } else if (dir && win.parts) {
                if (!win.part)
                    return;
                const a = db.partAt(win.selected, win.part);
                db.mark("part:" + win.part);
                db.setPart(win.selected, win.part, {
                    x: a.x + dir[0] * n,
                    y: a.y + dir[1] * n
                });
            } else if (dir && win.selected && db.frame(win.selected)) {
                db.mark("keys:" + win.selected);
                db.move(db.grab(win.selected), dir[0] * n, dir[1] * n);
            } else
                ev.accepted = false;
        }

        MouseArea {
            anchors.fill: parent
            onPressed: if (win.parts)
                win.part = ""
            else
                win.select("")
        }

        Item {
            id: frames
            visible: !win.live && !win.parts
            anchors.fill: parent
            Repeater {
                model: db.ids
                Frame {
                    conf: theme
                    store: db
                    host: win
                }
            }
        }
        Item {
            anchors.fill: parent
            Repeater {
                model: win.partKey ? win.partKey.split(",") : []
                PartFrame {
                    conf: theme
                    store: db
                    host: win
                }
            }
        }
        Repeater {
            model: win.guides
            Rectangle {
                required property var modelData
                x: modelData.v ? Math.min(modelData.at, keys.width - 1) : 0
                y: modelData.v ? 0 : Math.min(modelData.at, keys.height - 1)
                width: modelData.v ? 1 : keys.width
                height: modelData.v ? keys.height : 1
                color: theme.cAccent2
            }
        }

        PropCard {
            id: card
            readonly property var f: win.selected ? db.frame(win.selected) : null
            conf: theme
            store: db
            wid: win.selected
            visible: win.selected !== ""
            x: f && f.x + f.w / 2 > win.width / 2 ? theme.num("panel.margin", 14) : win.width - width - theme.num("panel.margin", 14)
            readonly property real minY: theme.get("panel.toolbar", "top") === "bottom" ? 50 : bar.y + bar.height + 10
            wallDir: win.wallDir
            home: Quickshell.env("HOME")
            maxHeight: parent.height - minY - (theme.get("panel.toolbar", "top") === "bottom" ? parent.height - bar.y + 10 : 20)
            y: Math.max(minY, (parent.height - height) / 2)
            onDone: keys.forceActiveFocus()
            onCopyAsked: win.copySelected()
            parts: win.parts
            onPartsAsked: {
                win.parts = !win.parts;
                win.part = "";
                win.note = win.parts ? "Drag the parts of the player, the dot is for size, Esc when done" : "";
            }
            onAsk: (m, i) => win.askFile(m, i)
            onRemoveAsked: win.removeSelected()
        }

        Rectangle {
            id: bar
            anchors.horizontalCenter: parent.horizontalCenter
            readonly property real gap: theme.num("panel.toolbarMargin", 54)
            y: theme.get("panel.toolbar", "top") === "bottom" ? parent.height - height - gap : gap
            width: Math.min(parent.width - 20, tools.implicitWidth + 28)
            height: tools.implicitHeight + 20
            radius: height / 2
            color: theme.alpha(theme.cBg, theme.num("panel.opacity", 0.92))
            border.width: 1
            border.color: theme.alpha(theme.cAccent2, 0.5)
            MouseArea {
                anchors.fill: parent
            }

            Row {
                id: tools
                anchors.centerIn: parent
                spacing: 6
                Flickable {
                    width: Math.min(chips.implicitWidth, win.width - 600)
                    height: 30
                    clip: true
                    contentWidth: chips.implicitWidth
                    flickableDirection: Flickable.HorizontalFlick
                    boundsBehavior: Flickable.StopAtBounds
                    Row {
                        id: chips
                        spacing: 6
                        Repeater {
                            model: db.allIds
                            Btn {
                                required property string modelData
                                readonly property string full: db.nameOf(modelData)
                                conf: theme
                                label: full.length > 18 ? full.slice(0, 16) + "…" : full
                                active: win.selected === modelData
                                dim: !db.isOn(modelData)
                                onClicked: win.select(modelData)
                            }
                        }
                    }
                    WheelHandler {
                        onWheel: w => {
                            const p = parent;
                            const end = Math.max(0, p.contentWidth - p.width);
                            p.contentX = Math.max(0, Math.min(end, p.contentX - (w.angleDelta.y || w.angleDelta.x)));
                        }
                    }
                }
                Btn {
                    conf: theme
                    label: "+ Widget"
                    tint: theme.cAccent2
                    active: win.adding
                    onClicked: {
                        if (win.adding)
                            win.adding = false;
                        else {
                            win.select("");
                            win.askFile("widget", -1);
                        }
                    }
                }
                Rectangle {
                    width: 1
                    height: 30
                    color: theme.alpha(theme.cSub, 0.4)
                }
                Btn {
                    conf: theme
                    label: "↶"
                    enabled: db.undoList.length > 0
                    onClicked: db.undo()
                }
                Btn {
                    conf: theme
                    label: "↷"
                    enabled: db.redoList.length > 0
                    onClicked: db.redo()
                }
                Btn {
                    visible: db.stale
                    conf: theme
                    label: "Reload"
                    tint: theme.cDanger
                    onClicked: db.reload()
                }
                Btn {
                    conf: theme
                    label: "Save"
                    active: db.pending
                    onClicked: win.save()
                }
                Btn {
                    conf: theme
                    label: "Exit"
                    onClicked: win.leave()
                }
            }
        }
        Rectangle {
            readonly property string msg: db.error || (link.failed ? "The wallpaper doesn't answer, is wallpaper_parallax running?" : win.note)
            visible: msg !== ""
            anchors.horizontalCenter: parent.horizontalCenter
            y: bar.y + (theme.get("panel.toolbar", "top") === "bottom" ? -height - 8 : bar.height + 8)
            width: info.implicitWidth + 28
            height: info.implicitHeight + 12
            radius: height / 2
            color: theme.alpha(theme.cBg, 0.92)
            Text {
                id: info
                anchors.centerIn: parent
                text: parent.msg
                color: db.error || link.failed || win.sure ? theme.cDanger : theme.cText
                font.family: theme.textFont
                font.pixelSize: theme.fs("label", 13)
            }
        }
        AddPanel {
            id: picker
            visible: win.adding
            conf: theme
            wallDir: win.wallDir
            home: Quickshell.env("HOME")
            anchors.centerIn: parent
            width: Math.min(900, parent.width - 40)
            height: Math.min(680, parent.height - 300)
            onPicked: p => win.gotFile(p)
            onPickedAll: l => {
                win.adding = false;
                db.setLayers(l.map(f => ({
                    file: win.short(f),
                    crop: true
                })));
            }
            onClosed: win.adding = false
        }
    }
}
