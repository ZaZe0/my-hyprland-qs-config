import QtQuick

Rectangle {
    id: btn

    required property var conf
    property string label: ""
    property bool active: false
    property bool dim: false
    property color tint: conf.cText
    signal clicked

    implicitWidth: Math.max(implicitHeight, t.implicitWidth + 24)
    implicitHeight: 30
    radius: height / 2
    opacity: enabled ? 1 : 0.4
    color: active ? conf.cAccent : conf.alpha(conf.cCard, ma.containsMouse ? 1 : 0.75)
    Behavior on color {
        ColorAnimation {
            duration: 120
        }
    }

    Text {
        id: t
        anchors.centerIn: parent
        text: btn.label
        color: btn.active ? btn.conf.cOnAccent : (btn.dim ? btn.conf.cSub : btn.tint)
        font.family: btn.conf.textFont
        font.pixelSize: btn.conf.fs("label", 13)
        font.strikeout: btn.dim
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
}
