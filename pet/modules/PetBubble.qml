import QtQuick

// what the cat says
Rectangle {
    id: bubble

    property string text: ""
    property bool on: false
    property var theme: ({})
    property real petX: 0          // center of the cat
    property real bottomY: 0       // sits above this
    property real areaW: 0

    width: Math.min(300, measure.implicitWidth) + 24
    height: label.implicitHeight + 16
    radius: 12
    color: theme.bg || "#1a1b26"
    border.width: 1
    border.color: theme.border || "#7aa2f7"
    opacity: on ? 1 : 0
    visible: opacity > 0.01
    x: Math.max(8, Math.min(areaW - width - 8, petX - width / 2))
    y: Math.max(4, bottomY - height - 10)

    Behavior on opacity { NumberAnimation { duration: 140 } }

    Text {
        id: measure
        visible: false
        textFormat: Text.PlainText
        text: bubble.text
        font.pixelSize: 13
        font.bold: true
    }

    // the little tail
    Rectangle {
        width: 12
        height: 12
        rotation: 45
        z: -1
        x: Math.max(10, Math.min(bubble.width - 22, bubble.petX - bubble.x - 6))
        y: bubble.height - 7
        color: bubble.color
        border.width: 1
        border.color: bubble.border.color
    }

    Text {
        id: label
        x: 12
        y: 8
        width: parent.width - 24
        textFormat: Text.PlainText
        text: bubble.text
        wrapMode: Text.Wrap
        color: bubble.theme.text || "#c0caf5"
        font.pixelSize: 13
        font.bold: true
    }
}
