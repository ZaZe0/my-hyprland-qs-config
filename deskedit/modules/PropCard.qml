import QtQuick
import QtQuick.Layouts

Rectangle {
    id: card

    required property var conf
    required property var store
    required property string wid
    required property string wallDir
    required property string home
    property real maxHeight: 900
    property var opened: ({
        "": true
    })
    readonly property string kind: store.kindOf(wid)
    readonly property string rowKey: JSON.stringify(store.rows(wid))
    signal done
    signal removeAsked
    signal copyAsked
    property bool parts: false
    signal partsAsked
    signal ask(string mode, int index)

    width: conf.num("panel.cardWidth", 340)
    height: Math.min(maxHeight, head.implicitHeight + col.implicitHeight + (foot.visible ? foot.implicitHeight + 12 : 0) + 44)
    radius: conf.num("panel.border.radius", 22)
    color: conf.alpha(conf.cBg, conf.num("panel.opacity", 0.92))
    onWidChanged: flick.contentY = 0

    MouseArea {
        anchors.fill: parent
        onPressed: card.done()
        onWheel: w => w.accepted = true
    }

    RowLayout {
        id: head
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: 16
        }
        Text {
            Layout.fillWidth: true
            text: card.store.nameOf(card.wid)
            elide: Text.ElideMiddle
            color: card.conf.cText
            font.family: card.conf.textFont
            font.pixelSize: card.conf.fs("title", 15)
            font.bold: true
        }
        Btn {
            visible: card.kind !== "parallax"
            conf: card.conf
            implicitHeight: 26
            active: card.store.isOn(card.wid)
            label: active ? "On" : "Off"
            onClicked: {
                card.done();
                card.store.setOn(card.wid, !active);
            }
        }
    }

    Flickable {
        id: flick
        anchors {
            left: parent.left
            right: parent.right
            top: head.bottom
            bottom: foot.visible ? foot.top : parent.bottom
            margins: 16
            topMargin: 12
            bottomMargin: foot.visible ? 12 : 16
        }
        clip: true
        contentWidth: width
        contentHeight: col.implicitHeight
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: col
            width: flick.width - 6
            spacing: 10

            Loader {
                Layout.fillWidth: true
                active: card.kind === "parallax"
                visible: active
                sourceComponent: Layers {
                    conf: card.conf
                    store: card.store
                    wallDir: card.wallDir
                    home: card.home
                    onDone: card.done()
                    onAsk: (m, i) => card.ask(m, i)
                }
            }
            Repeater {
                model: JSON.parse(card.rowKey)
                ColumnLayout {
                    id: grp
                    required property var modelData
                    readonly property bool open: card.opened[modelData.key] === true
                    Layout.fillWidth: true
                    spacing: 8
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 28
                        radius: 10
                        color: card.conf.alpha(card.conf.cCard, gma.containsMouse ? 1 : 0.6)
                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: 10
                                verticalCenter: parent.verticalCenter
                            }
                            text: (grp.open ? "▾  " : "▸  ") + grp.modelData.title
                            color: grp.open ? card.conf.cAccent : card.conf.cText
                            font.family: card.conf.textFont
                            font.pixelSize: card.conf.fs("label", 13)
                        }
                        Text {
                            anchors {
                                right: parent.right
                                rightMargin: 10
                                verticalCenter: parent.verticalCenter
                            }
                            text: grp.modelData.rows.length
                            color: card.conf.cSub
                            font.family: card.conf.textFont
                            font.pixelSize: card.conf.fs("small", 11)
                        }
                        MouseArea {
                            id: gma
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                card.done();
                                card.opened = Object.assign({}, card.opened, {
                                    [grp.modelData.key]: !grp.open
                                });
                            }
                        }
                    }
                    Repeater {
                        model: grp.open ? grp.modelData.rows : []
                        Field {
                            required property var modelData
                            Layout.fillWidth: true
                            conf: card.conf
                            store: card.store
                            spec: modelData
                            base: card.store.path(card.wid)
                            onDone: card.done()
                        }
                    }
                }
            }
        }
    }
    Rectangle {
        visible: flick.contentHeight > flick.height + 1
        x: card.width - 9
        y: flick.y + flick.visibleArea.yPosition * flick.height
        width: 3
        height: flick.visibleArea.heightRatio * flick.height
        radius: 2
        color: card.conf.alpha(card.conf.cSub, 0.6)
    }

    Flow {
        id: foot
        visible: card.kind !== "parallax" && card.kind !== "cursor"
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: 16
        }
        spacing: 6
        Btn {
            conf: card.conf
            visible: card.kind === "player"
            active: card.parts
            label: "Move parts"
            onClicked: {
                card.done();
                card.partsAsked();
            }
        }
        Btn {
            conf: card.conf
            visible: card.parts
            label: "Reset"
            onClicked: {
                card.done();
                card.store.resetParts(card.wid);
            }
        }
        Btn {
            conf: card.conf
            label: "Copy"
            onClicked: {
                card.done();
                card.copyAsked();
            }
        }
        Btn {
            conf: card.conf
            visible: card.store.isItem(card.wid)
            label: "Another file…"
            onClicked: {
                card.done();
                card.ask("replace", -1);
            }
        }
        Btn {
            conf: card.conf
            visible: card.store.canRemove(card.wid)
            tint: card.conf.cDanger
            label: "Delete"
            onClicked: card.removeAsked()
        }
    }
    BorderFx {
        anchors.fill: parent
        spec: card.conf.border
    }
}
