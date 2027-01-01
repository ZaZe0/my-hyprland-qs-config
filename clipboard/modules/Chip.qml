import QtQuick

Rectangle {
    id: chip

    required property var conf
    property string label: ""
    property bool active: false
    property color tint: conf.cAccent
    signal clicked()

    implicitWidth: t.implicitWidth + 24
    implicitHeight: 28
    radius: 14
    color: active ? tint : conf.alpha(conf.cCard, ma.containsMouse ? 1 : 0.7)
    Behavior on color { ColorAnimation { duration: 120 } }

    Text {
        id: t
        anchors.centerIn: parent
        text: chip.label
        color: chip.active ? chip.conf.cOnAccent : chip.conf.cText
        font.family: chip.conf.textFont
        font.pixelSize: chip.conf.fs("small", 11) + 1
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.clicked()
    }
}
