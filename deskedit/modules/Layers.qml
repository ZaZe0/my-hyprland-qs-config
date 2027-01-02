import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: ls

    required property var conf
    required property var store
    required property string wallDir
    required property string home
    property int current: -1
    signal done
    signal ask(string mode, int index)

    readonly property int count: store.layers().length
    onCountChanged: if (current >= count)
        current = -1
    spacing: 6

    function url(p) {
        p = String(p || "").replace(/^~/, home);
        if (p && p[0] !== "/")
            p = wallDir + "/" + p.replace(/^\.\//, "");
        return p ? "file://" + p.split("/").map(encodeURIComponent).join("/") : "";
    }

    Text {
        text: "Layers, far to near"
        color: ls.conf.cSub
        font.family: ls.conf.textFont
        font.pixelSize: ls.conf.fs("small", 11)
    }
    Repeater {
        model: ls.count
        ColumnLayout {
            id: lr
            required property int index
            readonly property var lay: ls.store.layers()[index] || ({})
            readonly property bool open: ls.current === index
            Layout.fillWidth: true
            spacing: 6
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 40
                radius: 10
                color: ls.conf.alpha(ls.conf.cCard, lr.open || rma.containsMouse ? 1 : 0.6)
                border.width: lr.open ? 1 : 0
                border.color: ls.conf.cAccent
                MouseArea {
                    id: rma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        ls.done();
                        ls.current = lr.open ? -1 : lr.index;
                    }
                }
                RowLayout {
                    anchors {
                        fill: parent
                        leftMargin: 8
                        rightMargin: 6
                    }
                    spacing: 6
                    Image {
                        Layout.preferredWidth: 48
                        Layout.preferredHeight: 30
                        source: ls.url(lr.lay.file)
                        sourceSize: Qt.size(96, 60)
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        cache: false
                    }
                    Text {
                        Layout.fillWidth: true
                        text: lr.index + " · " + String(lr.lay.file || "").split("/").pop()
                        elide: Text.ElideMiddle
                        color: ls.conf.cText
                        font.family: ls.conf.textFont
                        font.pixelSize: ls.conf.fs("label", 13)
                    }
                    Btn {
                        conf: ls.conf
                        implicitHeight: 24
                        implicitWidth: 24
                        label: "↑"
                        enabled: lr.index > 0
                        onClicked: {
                            ls.current = -1;
                            ls.store.moveLayer(lr.index, -1);
                        }
                    }
                    Btn {
                        conf: ls.conf
                        implicitHeight: 24
                        implicitWidth: 24
                        label: "↓"
                        enabled: lr.index < ls.count - 1
                        onClicked: {
                            ls.current = -1;
                            ls.store.moveLayer(lr.index, 1);
                        }
                    }
                    Btn {
                        conf: ls.conf
                        implicitHeight: 24
                        implicitWidth: 24
                        label: "✕"
                        tint: ls.conf.cDanger
                        enabled: ls.count > 1
                        onClicked: {
                            ls.current = -1;
                            ls.store.removeLayer(lr.index);
                        }
                    }
                }
            }
            Loader {
                Layout.fillWidth: true
                Layout.leftMargin: 10
                active: lr.open
                visible: active
                sourceComponent: ColumnLayout {
                    spacing: 8
                    Btn {
                        conf: ls.conf
                        implicitHeight: 26
                        label: "Replace the picture"
                        onClicked: ls.ask("layerFile", lr.index)
                    }
                    Repeater {
                        model: ls.store.layerRows()
                        Field {
                            required property var modelData
                            Layout.fillWidth: true
                            conf: ls.conf
                            store: ls.store
                            spec: modelData
                            base: ["parallax", "layers", lr.index]
                            onDone: ls.done()
                        }
                    }
                }
            }
        }
    }
    RowLayout {
        spacing: 6
        Btn {
            conf: ls.conf
            label: "+ Layer"
            onClicked: ls.ask("layer", -1)
        }
        Btn {
            conf: ls.conf
            label: "Another wallpaper…"
            onClicked: ls.ask("folder", -1)
        }
        Btn {
            conf: ls.conf
            label: "⇅"
            enabled: ls.count > 1
            onClicked: {
                ls.current = -1;
                ls.store.setLayers(ls.store.layers().slice().reverse());
            }
        }
    }
}
