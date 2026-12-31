import QtQuick

Rectangle {
    id: t
    property var ed
    property bool on: false
    signal toggled(bool v)

    implicitWidth: 42
    implicitHeight: 22
    radius: 11
    color: on ? ed.cAcc : ed.alpha(ed.cText, 0.16)
    Behavior on color { ColorAnimation { duration: 150 } }

    Rectangle {
        width: 16; height: 16; radius: 8
        y: 3
        x: t.on ? t.width - 19 : 3
        color: t.on ? t.ed.cOn : t.ed.cText
        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    }
    MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onPressed: t.ed.drop(); onClicked: t.toggled(!t.on) }
}
