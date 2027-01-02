import QtQuick
import Qt.labs.folderlistmodel

Rectangle {
    id: add

    required property var conf
    required property string wallDir
    required property string home
    property string dir: ""
    property string mode: "widget"
    readonly property bool still: mode !== "widget" && mode !== "replace"
    signal picked(string path)
    signal pickedAll(var paths)
    signal closed

    readonly property var places: {
        const l = conf.get("add.places", null);
        return l && l.length ? Array.from(l).map(String) : ["./assets", "~/Pictures", "~/Downloads", "~/Videos"];
    }
    function full(p) {
        return p.replace(/^~/, home).replace(/^\.(?=\/|$)/, wallDir);
    }
    function url(p) {
        return "file://" + p.split("/").map(encodeURIComponent).join("/");
    }
    function isVideo(p) {
        return /\.(mp4|webm|mkv|mov|avi)$/i.test(p);
    }
    onVisibleChanged: if (visible && (!dir || still))
        dir = full(still ? "./assets/parallax_backgrounds" : places[0])
    function all() {
        const out = [];
        // parallax_generator leaves a preview and a depth map next to the layers
        const extra = /\/(_[^\/]*|preview\.\w+)$/;
        for (let i = 0; i < files.count; i++) {
            const f = String(files.get(i, "filePath"));
            if (!files.isFolder(i) && !extra.test(f))
                out.push(f);
        }
        const key = s => s.replace(/\d+/g, n => n.padStart(8, "0")).toLowerCase();
        return out.sort((a, b) => key(a) < key(b) ? -1 : 1);
    }

    radius: conf.num("panel.border.radius", 22)
    color: conf.alpha(conf.cBg, 0.97)
    MouseArea {
        anchors.fill: parent
    }
    BorderFx {
        anchors.fill: parent
        spec: add.conf.border
    }

    FolderListModel {
        id: files
        folder: add.dir ? add.url(add.dir) : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.svg", "*.bmp"].concat(add.still ? [] : ["*.gif", "*.apng", "*.mp4", "*.webm", "*.mkv", "*.mov", "*.avi"])
        caseSensitive: false
        showDirsFirst: true
        showOnlyReadable: true
    }

    Row {
        id: top
        anchors {
            left: parent.left
            top: parent.top
            margins: 18
        }
        spacing: 6
        Btn {
            conf: add.conf
            label: "↑"
            enabled: add.dir.length > 1
            onClicked: add.dir = add.dir.replace(/\/[^\/]*$/, "") || "/"
        }
        Repeater {
            model: add.places
            Btn {
                required property string modelData
                conf: add.conf
                label: modelData.split("/").pop()
                active: add.dir === add.full(modelData)
                onClicked: add.dir = add.full(modelData)
            }
        }
    }
    Btn {
        id: close
        anchors {
            right: parent.right
            top: parent.top
            margins: 18
        }
        conf: add.conf
        label: "✕"
        onClicked: add.closed()
    }
    Text {
        id: where
        anchors {
            left: parent.left
            right: parent.right
            top: top.bottom
            margins: 18
            topMargin: 8
        }
        text: ({
            widget: "New widget",
            replace: "Another file for the widget",
            layer: "New layer (goes to the front)",
            layerFile: "Another picture for the layer",
            folder: "Folder with layers, or click one picture"
        })[add.mode] + "  ·  " + add.dir.replace(add.home, "~")
        elide: Text.ElideMiddle
        color: add.conf.cSub
        font.family: add.conf.textFont
        font.pixelSize: add.conf.fs("small", 11)
    }

    Btn {
        id: take
        visible: add.mode === "folder" && files.status === FolderListModel.Ready && files.count > 0 && !files.isFolder(files.count - 1)
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            margins: 18
        }
        conf: add.conf
        active: true
        label: "Use every picture here as a layer"
        onClicked: add.pickedAll(add.all())
    }
    GridView {
        id: grid
        anchors {
            left: parent.left
            right: parent.right
            top: where.bottom
            bottom: take.visible ? take.top : parent.bottom
            margins: 18
            topMargin: 10
        }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 140)))
        cellHeight: 130
        model: files
        delegate: Item {
            id: cell
            required property string fileName
            required property string filePath
            required property bool fileIsDir
            readonly property bool video: !fileIsDir && add.isVideo(fileName)
            width: grid.cellWidth
            height: grid.cellHeight
            Rectangle {
                anchors {
                    fill: parent
                    margins: 4
                }
                radius: 12
                color: add.conf.alpha(add.conf.cCard, ma.containsMouse ? 1 : 0.6)
                border.width: ma.containsMouse ? 1 : 0
                border.color: add.conf.cAccent2
                Image {
                    anchors {
                        fill: parent
                        margins: 8
                        bottomMargin: 26
                    }
                    visible: !cell.fileIsDir && !cell.video
                    source: visible ? add.url(cell.filePath) : ""
                    asynchronous: true
                    cache: false
                    fillMode: Image.PreserveAspectFit
                    sourceSize: Qt.size(240, 180)
                }
                Text {
                    anchors {
                        centerIn: parent
                        verticalCenterOffset: -9
                    }
                    visible: cell.fileIsDir || cell.video
                    text: cell.fileIsDir ? "\uf07b" : "\uf03d"
                    color: cell.fileIsDir ? add.conf.cAccent : add.conf.cAccent2
                    font.family: add.conf.iconFont
                    font.pixelSize: 34
                }
                Text {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                        margins: 7
                    }
                    horizontalAlignment: Text.AlignHCenter
                    text: cell.fileName
                    textFormat: Text.PlainText
                    elide: Text.ElideMiddle
                    color: add.conf.cText
                    font.family: add.conf.textFont
                    font.pixelSize: add.conf.fs("small", 11)
                }
                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (cell.fileIsDir)
                        add.dir = cell.filePath
                    else
                        add.picked(cell.filePath)
                }
            }
        }
        Text {
            anchors.centerIn: parent
            visible: files.status === FolderListModel.Ready && files.count === 0
            text: "No pictures or videos here"
            color: add.conf.cSub
            font.family: add.conf.textFont
            font.pixelSize: add.conf.fs("label", 13)
        }
    }
}
