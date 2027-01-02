import QtQuick

// frame around one part of the player: cover, title, buttons...
Item {
    id: pf

    required property string modelData
    required property var conf
    required property var store
    required property var host
    readonly property string wid: host.selected
    readonly property var box: host.partBoxes[modelData] || [0, 0, 0, 0]
    readonly property var at: store.partAt(wid, modelData)
    readonly property bool current: host.part === modelData
    readonly property color tint: current ? conf.cAccent : conf.cAccent2

    width: box[2] * at.size
    height: Math.max(14, box[3] * at.size)
    x: store.val(store.path(wid).concat("x"), 0) + box[0] + at.x + (box[2] - width) / 2
    y: store.val(store.path(wid).concat("y"), 0) + box[1] + at.y + (box[3] - height) / 2
    z: -width * height / 1e4

    Rectangle {
        anchors.fill: parent
        radius: 4
        color: pf.conf.alpha(pf.tint, pf.current ? 0.16 : ma.containsMouse ? 0.14 : 0.05)
        border.width: pf.current ? 2 : 1
        border.color: pf.tint
    }
    Text {
        anchors {
            left: parent.left
            bottom: parent.top
            bottomMargin: 1
        }
        visible: pf.current || ma.containsMouse
        text: pf.store.partNames[pf.modelData]
        color: pf.tint
        style: Text.Outline
        styleColor: pf.conf.cBg
        font.family: pf.conf.textFont
        font.pixelSize: pf.conf.fs("small", 11)
    }

    component Drag: MouseArea {
        property var start: null
        property point from
        property bool moved: false
        signal dragged(var s, real dx, real dy)
        hoverEnabled: true
        preventStealing: true
        onPressed: m => {
            pf.host.pickPart(pf.modelData);
            start = {
                x: pf.at.x,
                y: pf.at.y,
                size: pf.at.size,
                w: pf.width,
                h: pf.height
            };
            from = mapToItem(pf.parent, m.x, m.y);
            moved = false;
        }
        onPositionChanged: m => {
            if (!pressed || !start)
                return;
            const p = mapToItem(pf.parent, m.x, m.y);
            if (!moved) {
                if (Math.abs(p.x - from.x) + Math.abs(p.y - from.y) < 3)
                    return;
                moved = true;
                pf.store.mark("");
            }
            dragged(start, p.x - from.x, p.y - from.y);
        }
        onReleased: start = null
        onCanceled: start = null
    }
    Drag {
        id: ma
        anchors.fill: parent
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        onDragged: (s, dx, dy) => pf.store.setPart(pf.wid, pf.modelData, {
            x: s.x + dx,
            y: s.y + dy
        })
    }
    Rectangle {
        visible: pf.current
        x: parent.width - 7
        y: parent.height - 7
        width: 14
        height: 14
        radius: 7
        color: pf.conf.cAccent
        border.width: 2
        border.color: pf.conf.cBg
        Drag {
            anchors {
                fill: parent
                margins: -6
            }
            cursorShape: Qt.SizeFDiagCursor
            onDragged: (s, dx, dy) => pf.store.setPart(pf.wid, pf.modelData, {
                size: s.size * (1 + 2 * (Math.abs(dx) * s.w > Math.abs(dy) * s.h ? dx / s.w : dy / Math.max(20, s.h)))
            })
        }
    }
}
