import QtQuick

Rectangle {
    id: btn

    required property var conf
    property string icon: ""
    property color tint: conf.cText
    signal clicked()

    width: 28
    height: 28
    radius: 14
    color: ma.containsMouse ? tint : conf.alpha(conf.cBg, 0.85)
    Behavior on color { ColorAnimation { duration: 120 } }

    Text {
        anchors.centerIn: parent
        text: btn.icon
        font.family: btn.conf.iconFont
        font.pixelSize: btn.conf.fs("icon", 15) - 2
        color: ma.containsMouse ? btn.conf.cOnAccent : btn.tint
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
}
