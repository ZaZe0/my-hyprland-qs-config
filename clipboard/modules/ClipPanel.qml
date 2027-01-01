import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

// ZaZe0_NotO
PanelWindow {
    id: win

    property bool open: false
    property real closedAt: 0
    property var entries: []
    property string filter: "all"
    property bool confirming: false
    property point cursor: Qt.point(0, 0)
    readonly property string script: Quickshell.shellPath("modules/clip.sh")
    readonly property var filters: ["all", "text", "image", "pin"]

    Config { id: conf }

    // a click outside closes the panel before toggle comes, without the check it would open again
    function toggle() {
        if (!open && Date.now() - closedAt < 400) return
        open = !open
    }
    onOpenChanged: {
        confirming = false
        if (!open) { closedAt = Date.now(); return }
        if (conf.get("behavior.resetOnOpen", true) !== false) {
            search.text = ""
            const f = String(conf.get("behavior.startFilter", "all"))
            filter = filters.indexOf(f) >= 0 ? f : "all"
        }
        list.currentIndex = 0
        list.positionViewAtBeginning()
        search.forceActiveFocus()
        refresh()
    }

    function refresh() { if (lister.running) lister.again = true; else lister.running = true }

    Process {
        id: lister
        property bool again: false
        command: ["bash", win.script, "list", String(Math.max(20, Math.round(conf.num("items.previewChars", 400))))]
        stdout: StdioCollector { onStreamFinished: win.parse(text) }
        onExited: if (again) { again = false; Qt.callLater(win.refresh) }
    }
    function parse(src) {
        const out = []
        const lines = src.split("\n")
        for (let i = 0; i < lines.length; i++) {
            const a = lines[i].indexOf("\t"), b = lines[i].indexOf("\t", a + 1)
            if (a < 0 || b < 0) continue
            const text = lines[i].slice(b + 1)
            const m = /^\[\[ binary data (.+?) (png|jpe?g|gif|bmp|webp|tiff) (\d+)x(\d+) \]\]$/.exec(text)
            out.push({
                kind: lines[i].slice(0, a), id: lines[i].slice(a + 1, b), text: text,
                image: !!m, info: m ? m[3] + "×" + m[4] + "  ·  " + m[1] : ""
            })
        }
        const keep = list.currentIndex, was = view[keep]
        entries = out
        const same = was && keep > 0 ? view.findIndex(e => e.kind === was.kind && e.id === was.id) : -1
        list.currentIndex = Math.max(0, Math.min(same >= 0 ? same : keep, view.length - 1))
    }

    readonly property var view: {
        const q = search.text.trim().toLowerCase(), f = filter
        const res = entries.filter(e => {
            if (f === "text" && e.image) return false
            if (f === "image" && !e.image) return false
            if (f === "pin" && e.kind !== "P") return false
            return !q || e.text.toLowerCase().indexOf(q) >= 0
        })
        if (f !== "pin" && conf.get("behavior.showPinsFirst", true) === false)
            return res.filter(e => e.kind !== "P").concat(res.filter(e => e.kind === "P"))
        return res
    }

    property var queue: []
    function run(args) { queue = queue.concat([args]); next() }
    function next() {
        if (worker.running || !queue.length) return
        worker.command = ["bash", script].concat(queue[0])
        queue = queue.slice(1)
        worker.running = true
    }
    Process {
        id: worker
        onExited: (code) => {
            if (code !== 0) console.warn("[clipboard] clip.sh: exit code " + code)
            win.refresh()
            Qt.callLater(win.next)
        }
    }

    function copy(e) {
        if (!e) return
        Quickshell.execDetached(["bash", script, "copy", e.kind, e.id])
        if (conf.get("behavior.closeOnCopy", true) !== false) open = false
    }
    function pin(e) { if (e) run(e.kind === "P" ? ["del", "P", e.id] : ["pin", e.id]) }
    function remove(e) { if (e && e.kind !== "P") run(["del", "H", e.id]) }
    function wipe() {
        if (!confirming) { confirming = true; confirmTimer.restart(); return }
        confirming = false
        run(["wipe"])
    }
    Timer { id: confirmTimer; interval: conf.num("behavior.confirmClearMs", 2500); onTriggered: win.confirming = false }

    function setFilter(f) { filter = f; list.currentIndex = 0; list.positionViewAtBeginning() }
    function move(k) {
        if (!view.length) return
        list.currentIndex = Math.max(0, Math.min(view.length - 1, list.currentIndex + k))
        list.positionViewAtIndex(list.currentIndex, ListView.Contain)
    }

    readonly property string position: String(conf.get("panel.position", "center"))
    readonly property bool strip: position === "bottom"
    readonly property bool atCursor: position === "cursor"
    readonly property real gap: conf.num("panel.margin", 10)
    readonly property real scrW: screen ? screen.width : 1920
    readonly property real scrH: screen ? screen.height : 1080

    Process {
        id: cursorProc
        running: win.open && win.atCursor
        command: ["hyprctl", "cursorpos", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { const p = JSON.parse(text); win.cursor = Qt.point(p.x - win.screen.x, p.y - win.screen.y) } catch (e) {}
                win.cursorReady = true
            }
        }
    }
    property bool cursorReady: false

    property real shown: open && (!atCursor || cursorReady) ? 1 : 0
    Behavior on shown { NumberAnimation { duration: conf.num("panel.animMs", 180); easing.type: Easing.OutCubic } }
    visible: shown > 0.001
    onVisibleChanged: if (!visible) cursorReady = false

    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "clipboard"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusiveZone: 0
    exclusionMode: atCursor ? ExclusionMode.Ignore : ExclusionMode.Normal

    anchors {
        top: win.atCursor || win.position.indexOf("top") === 0
        bottom: win.position.indexOf("bottom") === 0
        left: win.atCursor || win.strip || win.position.indexOf("-left") > 0
        right: win.strip || win.position.indexOf("-right") > 0
    }
    margins {
        top: win.atCursor ? Math.max(win.gap, Math.min(win.cursor.y, win.scrH - win.implicitHeight - win.gap)) : win.gap
        left: win.atCursor ? Math.max(win.gap, Math.min(win.cursor.x, win.scrW - win.implicitWidth - win.gap)) : win.gap
        right: win.gap
        bottom: win.gap
    }
    implicitWidth: Math.min(conf.num("panel.width", 520), scrW - 2 * gap)
    implicitHeight: Math.min(strip ? conf.num("panel.stripHeight", 290) : conf.num("panel.height", 620), scrH - 2 * gap)

    HyprlandFocusGrab {
        windows: [win]
        active: win.open && win.visible
        onCleared: win.open = false
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: conf.num("panel.border.radius", 22)
        color: conf.alpha(conf.cBg, conf.num("panel.opacity", 0.9))
        opacity: win.shown
        transform: Translate { y: (1 - win.shown) * (win.position.indexOf("bottom") === 0 ? 1 : -1) * conf.num("panel.slide", 10) }

        BorderFx {
            anchors.fill: parent
            z: 100
            spec: conf.border
        }

        ColumnLayout {
            anchors { fill: parent; margins: conf.num("panel.padding", 16) }
            spacing: conf.num("panel.spacing", 10)

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 40
                radius: 20
                color: conf.alpha(conf.cCard, conf.num("panel.cardOpacity", 0.8))

                Text {
                    id: lens
                    x: 15
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\uf002"
                    color: conf.cSub
                    font.family: conf.iconFont
                    font.pixelSize: conf.fs("icon", 15)
                }
                TextInput {
                    id: search
                    anchors { left: lens.right; right: count.left; leftMargin: 10; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    clip: true
                    focus: true
                    color: conf.cText
                    selectionColor: conf.cAccent
                    selectedTextColor: conf.cOnAccent
                    font.family: conf.textFont
                    font.pixelSize: conf.fs("search", 15)
                    onTextEdited: { list.currentIndex = 0; list.positionViewAtBeginning() }

                    Keys.priority: Keys.BeforeItem
                    Keys.onPressed: (ev) => {
                        const ctrl = ev.modifiers & Qt.ControlModifier
                        const k = ev.key
                        ev.accepted = true
                        if (k === Qt.Key_Escape) win.open = false
                        else if (k === Qt.Key_Return || k === Qt.Key_Enter) win.copy(win.view[list.currentIndex])
                        else if (k === Qt.Key_Down || (win.strip && k === Qt.Key_Right)) win.move(1)
                        else if (k === Qt.Key_Up || (win.strip && k === Qt.Key_Left)) win.move(-1)
                        else if (k === Qt.Key_PageDown) win.move(6)
                        else if (k === Qt.Key_PageUp) win.move(-6)
                        else if (k === Qt.Key_Delete) win.remove(win.view[list.currentIndex])
                        else if (k === Qt.Key_Tab || k === Qt.Key_Backtab) {
                            const n = win.filters.length, d = k === Qt.Key_Tab ? 1 : n - 1
                            win.setFilter(win.filters[(win.filters.indexOf(win.filter) + d) % n])
                        }
                        // 33 is the physical P key, works in any layout
                        else if (ctrl && (k === Qt.Key_P || ev.nativeScanCode === 33)) win.pin(win.view[list.currentIndex])
                        else ev.accepted = false
                    }
                }
                Text {
                    visible: !search.text
                    anchors { left: search.left; verticalCenter: parent.verticalCenter }
                    text: conf.txt("search", "Search the clipboard…")
                    color: conf.cSub
                    font: search.font
                }
                Text {
                    id: count
                    anchors { right: parent.right; rightMargin: 15; verticalCenter: parent.verticalCenter }
                    text: win.view.length
                    color: conf.cSub
                    font.family: conf.textFont
                    font.pixelSize: conf.fs("small", 11)
                }
            }

            RowLayout {
                visible: conf.get("behavior.showFilters", true) !== false
                Layout.fillWidth: true
                spacing: 6
                Repeater {
                    model: win.filters
                    Chip {
                        required property string modelData
                        conf: conf_.ref
                        label: conf_.ref.txt(modelData, modelData)
                        active: win.filter === modelData
                        onClicked: win.setFilter(modelData)
                    }
                }
                Item { Layout.fillWidth: true }
                Chip {
                    conf: conf_.ref
                    tint: conf_.ref.cDanger
                    label: win.confirming ? conf_.ref.txt("confirm", "Sure?") : conf_.ref.txt("clear", "Clear")
                    active: win.confirming
                    onClicked: win.wipe()
                }
            }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: conf.num("items.gap", 6)
                orientation: win.strip ? ListView.Horizontal : ListView.Vertical
                boundsBehavior: Flickable.StopAtBounds
                model: win.visible ? win.view : []
                delegate: ClipItem {
                    conf: conf_.ref
                    script: win.script
                    strip: win.strip
                    stripH: list.height
                    current: index === list.currentIndex
                    onHovered: list.currentIndex = index
                    onPicked: win.copy(modelData)
                    onPinned: win.pin(modelData)
                    onRemoved: win.remove(modelData)
                }
                WheelHandler {
                    enabled: win.strip
                    onWheel: (w) => {
                        const d = w.angleDelta.y || w.angleDelta.x
                        list.contentX = Math.max(0, Math.min(Math.max(0, list.contentWidth - list.width), list.contentX - d))
                    }
                }
                Text {
                    anchors.centerIn: parent
                    visible: !win.view.length && !lister.running
                    text: win.entries.length ? conf.txt("notFound", "Nothing found") : conf.txt("empty", "Nothing here yet")
                    color: conf.cSub
                    font.family: conf.textFont
                    font.pixelSize: conf.fs("item", 13)
                }
            }

            Text {
                visible: conf.get("behavior.showHints", true) !== false
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: conf.txt("hints", "Enter copy · Ctrl+P pin · Del delete · Tab filter")
                color: conf.cSub
                font.family: conf.textFont
                font.pixelSize: conf.fs("small", 11)
            }
        }
    }

    QtObject { id: conf_; readonly property var ref: conf }
}
