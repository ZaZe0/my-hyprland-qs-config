import QtQuick
import QtQuick.Controls.Basic

Rectangle {
    id: b
    property var ed
    property string text: ""
    property string tip: ""
    property bool primary: false
    property bool on: false
    signal clicked()
    signal pressed()
    signal released()

    implicitWidth: Math.max(implicitHeight, lab.implicitWidth + 20)
    implicitHeight: ed.fs + 17
    radius: Math.min(height / 2, ed.cfg.radius * 0.7)
    opacity: enabled ? 1 : 0.35
    color: primary || on ? ed.cAcc : ed.alpha(ed.cText, ma.containsMouse && enabled ? 0.16 : 0.07)
    Behavior on color { ColorAnimation { duration: 120 } }

    Text {
        id: lab
        anchors.centerIn: parent
        text: b.text
        color: b.primary || b.on ? b.ed.cOn : b.ed.cText
        font.family: b.ed.cfg.font
        font.pixelSize: b.ed.fs
        font.bold: b.primary || b.on
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: { b.ed.drop(); b.pressed(); }
        onReleased: b.released()
        onCanceled: b.released()
        onClicked: b.clicked()
    }
    ToolTip {
        id: tt
        visible: b.tip !== "" && ma.containsMouse
        delay: 500
        y: b.height + 6
        contentItem: Text { text: b.tip; color: b.ed.cText; font.family: b.ed.cfg.font; font.pixelSize: b.ed.fs - 1 }
        background: Rectangle { color: b.ed.cfg.surface; radius: 8; border.width: 1; border.color: b.ed.alpha(b.ed.cfg.accent2, 0.5) }
    }
}
