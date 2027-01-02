import QtQuick

// 0..1
Row {
    id: s
    property var ed
    property real value: 0
    signal changed(real v)
    spacing: 10

    Item {
        id: track
        width: 170
        height: 30
        anchors.verticalCenter: parent.verticalCenter
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 6; radius: 3; color: s.ed.alpha(s.ed.cText, 0.14) }
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: knob.x + 8; height: 6; radius: 3; color: s.ed.cAcc }
        Rectangle {
            id: knob
            width: 16; height: 16; radius: 8
            anchors.verticalCenter: parent.verticalCenter
            x: Math.max(0, Math.min(1, s.value)) * (track.width - width)
            color: s.ed.cAcc
            border.width: 3
            border.color: s.ed.cfg.surface
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            function at(x) { s.changed(Math.round(Math.max(0, Math.min(1, (x - 8) / (track.width - 16))) * 100) / 100); }
            onPressed: m => { s.ed.drop(); at(m.x); }
            onPositionChanged: m => at(m.x)
        }
    }
    Input {
        ed: s.ed
        width: 64
        horizontalAlignment: TextInput.AlignHCenter
        value: String(s.value)
        onCommitted: t => {
            const x = Number(t.trim().replace(",", "."));
            if (t.trim() === "" || !isFinite(x)) { s.ed.say("This one needs a number", true); text = value; }
            else s.changed(x);
        }
    }
}
