import QtQuick

Rectangle {
    id: n
    property var ed
    property string label: ""
    property int count: 0
    property bool strong: false
    property bool on: false
    signal clicked()

    height: ed.fs + 17
    radius: Math.min(height / 2, ed.cfg.radius * 0.7)
    color: on ? ed.cAcc : ed.alpha(ed.cText, ma.containsMouse ? 0.1 : 0)

    Text {
        anchors { left: parent.left; right: num.left; leftMargin: 10; rightMargin: 6; verticalCenter: parent.verticalCenter }
        elide: Text.ElideRight
        text: n.label
        color: n.on ? n.ed.cOn : (n.strong ? n.ed.cAcc : n.ed.cText)
        font.family: n.ed.cfg.font
        font.pixelSize: n.ed.fs
        font.bold: n.on || n.strong
    }
    Text {
        id: num
        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        text: n.count || ""
        color: n.on ? n.ed.cOn : n.ed.cSub
        font.family: n.ed.cfg.font
        font.pixelSize: n.ed.fs - 2
    }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: n.clicked() }
}
