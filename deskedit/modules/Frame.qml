import QtQuick

Item {
    id: fr

    required property string modelData
    required property var conf
    required property var store
    required property var host
    readonly property var f: store.frame(modelData)
    readonly property bool current: host.selected === modelData
    readonly property bool on: store.isOn(modelData)
    readonly property bool topGrip: store.kindOf(modelData) === "visualizer" && store.styleOf(modelData) !== "circle"
    readonly property color tint: current ? conf.cAccent : conf.cAccent2

    visible: f !== null && (on || current)
    x: f ? f.x : 0
    y: f ? f.y : 0
    width: f ? f.w : 0
    height: f ? f.h : 0
    rotation: f ? f.rot : 0
    z: -width * height / 1e4

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: fr.conf.alpha(fr.tint, fr.current ? 0.10 : (ma.containsMouse ? 0.08 : 0.02))
        border.width: fr.current ? 2 : 1
        border.color: fr.conf.alpha(fr.tint, fr.on ? 0.95 : 0.4)
    }
    Rectangle {
        x: 6
        y: 6
        width: name.implicitWidth + 14
        height: name.implicitHeight + 6
        radius: height / 2
        color: fr.conf.alpha(fr.conf.cBg, 0.85)
        Text {
            id: name
            anchors.centerIn: parent
            text: fr.store.nameOf(fr.modelData) + (fr.on ? "" : " (off)")
            color: fr.tint
            font.family: fr.conf.textFont
            font.pixelSize: fr.conf.fs("small", 11)
        }
    }

    component Drag: MouseArea {
        property var start: null
        property point from
        property bool moved: false
        signal dragged(var s, real dx, real dy, bool free)
        hoverEnabled: true
        preventStealing: true
        onPressed: m => {
            fr.host.select(fr.modelData);
            start = fr.store.grab(fr.modelData);
            from = mapToItem(fr.parent, m.x, m.y);
            moved = false;
        }
        onPositionChanged: m => {
            if (!pressed || !start)
                return;
            const p = mapToItem(fr.parent, m.x, m.y);
            if (!moved) {
                if (Math.abs(p.x - from.x) + Math.abs(p.y - from.y) < 3)
                    return;
                moved = true;
                fr.store.mark("");
            }
            dragged(start, p.x - from.x, p.y - from.y, (m.modifiers & Qt.ShiftModifier) !== 0);
        }
        onReleased: {
            start = null;
            fr.host.clearGuides();
        }
        onCanceled: {
            start = null;
            fr.host.clearGuides();
        }
    }

    Drag {
        id: ma
        anchors.fill: parent
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        onDragged: (s, dx, dy, free) => {
            const d = free ? {
                dx: dx,
                dy: dy
            } : fr.host.snap(s, dx, dy);
            fr.store.move(s, d.dx, d.dy);
        }
    }
    Rectangle {
        visible: fr.current
        // the dot stays on the screen even if the corner doesn't
        x: Math.min(parent.width - width / 2 - 4, fr.rotation ? Infinity : fr.parent.width - fr.x - width)
        y: fr.topGrip ? Math.max(4 - height / 2, -fr.y) : Math.min(parent.height - height / 2 - 4, fr.rotation ? Infinity : fr.parent.height - fr.y - height)
        width: 18
        height: 18
        radius: 9
        color: fr.conf.cAccent
        border.width: 3
        border.color: fr.conf.cBg
        Drag {
            anchors {
                fill: parent
                margins: -6
            }
            cursorShape: fr.topGrip ? Qt.SizeVerCursor : Qt.SizeFDiagCursor
            onDragged: (s, dx, dy, free) => fr.store.resize(s, dx, dy)
        }
    }
}
