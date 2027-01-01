import Quickshell.Io
import QtQuick

Rectangle {
    id: item

    required property int index
    required property var modelData
    required property var conf
    required property string script
    property bool strip: false
    property bool current: false
    property real stripH: 200

    signal picked()
    signal pinned()
    signal removed()
    signal hovered()

    readonly property bool isPin: modelData.kind === "P"

    width: strip ? conf.num("items.stripCardWidth", 240) : (ListView.view ? ListView.view.width : 0)
    height: strip ? stripH : (modelData.image ? conf.num("items.imageHeight", 120) + 20 : label.implicitHeight + 20)
    radius: conf.num("items.radius", 12)
    color: conf.alpha(conf.cCard, conf.num("panel.cardOpacity", 0.8))
    border.width: current ? 2 : 0
    border.color: conf.cAccent2
    clip: true

    Process {
        id: thumb
        running: item.modelData.image
        command: ["bash", item.script, "thumb", item.modelData.kind, item.modelData.id]
        stdout: StdioCollector {
            onStreamFinished: { const p = text.trim(); if (p) pic.source = "file://" + encodeURI(p) }
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onPositionChanged: item.hovered()
        onClicked: (m) => {
            if (m.button === Qt.RightButton) item.pinned()
            else if (m.button === Qt.MiddleButton) item.removed()
            else item.picked()
        }
    }

    Text {
        id: label
        visible: !item.modelData.image
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10; leftMargin: item.isPin ? 32 : 12; rightMargin: 12 }
        height: item.strip ? item.height - 20 : implicitHeight
        text: item.modelData.text
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        elide: Text.ElideRight
        maximumLineCount: item.strip ? 99 : Math.max(1, item.conf.num("items.maxLines", 3))
        color: item.conf.cText
        font.family: item.conf.textFont
        font.pixelSize: item.conf.fs("item", 13)
    }

    Image {
        id: pic
        visible: item.modelData.image
        anchors { fill: parent; margins: 10; leftMargin: item.isPin ? 32 : 12; bottomMargin: item.strip ? 28 : 10 }
        asynchronous: true
        cache: false
        fillMode: Image.PreserveAspectFit
        horizontalAlignment: item.strip ? Image.AlignHCenter : Image.AlignLeft
        sourceSize.width: 480
        sourceSize.height: 480
    }
    Text {
        visible: item.modelData.image
        anchors { right: parent.right; bottom: parent.bottom; margins: 10 }
        text: item.modelData.info
        color: item.conf.cSub
        font.family: item.conf.textFont
        font.pixelSize: item.conf.fs("small", 11)
    }

    Text {
        visible: item.isPin
        x: 12
        y: 11
        text: "\uf08d"
        color: item.conf.cAccent
        font.family: item.conf.iconFont
        font.pixelSize: item.conf.fs("icon", 15) - 3
    }

    Row {
        visible: item.current
        anchors { right: parent.right; top: parent.top; margins: 6 }
        spacing: 4
        IconBtn {
            conf: item.conf
            icon: "\uf08d"
            tint: item.conf.cAccent
            onClicked: item.pinned()
        }
        IconBtn {
            conf: item.conf
            visible: !item.isPin
            icon: "\uf1f8"
            tint: item.conf.cDanger
            onClicked: item.removed()
        }
    }
}
