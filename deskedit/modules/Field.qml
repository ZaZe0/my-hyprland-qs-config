import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: fl

    required property var conf
    required property var store
    required property var spec
    required property var base
    property bool open: false
    signal done

    readonly property var p: base.concat(spec.t.split("."))
    readonly property var value: spec.type === "layer" ? null : store.val(p, spec.def)
    readonly property bool wide: spec.type === "text" || spec.type === "cmd" || spec.type === "list"
    function set(v) {
        if (spec.t === "style" && store.hasLook(base)) {
            store.restyle(base, v);
            return;
        }
        put(v);
    }
    function put(v) {
        store.mark(p.join("."));
        store.put([[p, v, spec.def]]);
    }

    spacing: 4

    RowLayout {
        Layout.fillWidth: true
        spacing: 8
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: fl.spec.label
                elide: Text.ElideRight
                color: fl.conf.cText
                font.family: fl.conf.textFont
                font.pixelSize: fl.conf.fs("label", 13)
            }
            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: fl.spec.note
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                color: fl.conf.cSub
                font.family: fl.conf.textFont
                font.pixelSize: fl.conf.fs("small", 11)
            }
        }
        Loader {
            visible: !fl.wide
            sourceComponent: ({
                num: cNum,
                bool: cBool,
                controls: cControls,
                color: cColor,
                choice: cChoice,
                font: cChoice,
                layer: cLayer,
                optnum: cOpt
            })[fl.spec.type] || null
        }
    }
    Loader {
        Layout.fillWidth: true
        visible: fl.wide
        active: fl.wide
        sourceComponent: cText
    }
    Loader {
        Layout.fillWidth: true
        visible: active
        active: fl.open
        sourceComponent: fl.spec.type === "color" ? cPick : fl.spec.type === "font" ? cFonts : cChips
    }

    Component {
        id: cNum
        NumField {
            conf: fl.conf
            step: fl.spec.step
            min: fl.spec.min
            max: fl.spec.max
            value: Number(fl.value) || 0
            onEdited: v => fl.set(v)
            onDone: fl.done()
        }
    }
    Component {
        id: cBool
        Btn {
            conf: fl.conf
            implicitHeight: 26
            active: fl.value === true
            label: active ? "Yes" : "No"
            onClicked: fl.set(!active)
        }
    }
    Component {
        id: cControls
        Btn {
            conf: fl.conf
            implicitHeight: 26
            active: !!fl.value
            label: active ? "Yes" : "No"
            onClicked: fl.set(active ? false : true)
        }
    }
    Component {
        id: cChoice
        Btn {
            readonly property string cur: String(fl.value || "")
            readonly property var hit: fl.spec.list ? fl.spec.list.find(x => x[0] === cur) : null
            readonly property string full: hit ? hit[1] : cur || "default"
            conf: fl.conf
            implicitHeight: 26
            label: (full.length > 16 ? full.slice(0, 15) + "…" : full) + (fl.open ? "  ▴" : "  ▾")
            onClicked: fl.open = !fl.open
        }
    }
    Component {
        id: cColor
        Row {
            spacing: 6
            Rectangle {
                width: 26
                height: 26
                radius: 8
                color: fl.value ? fl.value : "transparent"
                border.width: 1
                border.color: fl.conf.cSub
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: fl.open = !fl.open
                }
            }
            Box {
                width: 92
                conf: fl.conf
                value: String(fl.value)
                hint: "auto"
                onCommit: t => {
                    const c = t.trim().replace(/^(?=[0-9a-f]{6}$)/i, "#");
                    if (c === "" ? fl.spec.def === "" : /^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.test(c))
                        fl.set(c);
                }
                onDone: fl.done()
            }
        }
    }
    Component {
        id: cOpt
        Box {
            width: 66
            centered: true
            conf: fl.conf
            value: fl.value === null || fl.value === undefined ? "" : String(fl.value)
            hint: fl.spec.hint
            onCommit: t => {
                const v = Number(t.replace(",", "."));
                if (t.trim() === "")
                    fl.set(null);
                else if (isFinite(v))
                    fl.set(v);
            }
            onDone: fl.done()
        }
    }
    Component {
        id: cLayer
        Row {
            id: lr
            readonly property var pAt: fl.base.concat("atLayer")
            readonly property var pAfter: fl.base.concat("afterLayer")
            readonly property bool at: fl.store.val(pAt, null) !== null
            readonly property real n: Number(fl.store.val(at ? pAt : pAfter, 0))
            function put(onLayer, v) {
                fl.store.mark("layer");
                fl.store.put([[pAt, onLayer ? v : null], [pAfter, onLayer ? null : v]]);
            }
            spacing: 4
            Btn {
                conf: fl.conf
                implicitHeight: 26
                label: lr.at ? "on" : "after"
                onClicked: lr.put(!lr.at, lr.n)
            }
            NumField {
                conf: fl.conf
                value: lr.n
                min: lr.at ? 0 : -1
                max: 99
                onEdited: v => lr.put(lr.at, v)
                onDone: fl.done()
            }
        }
    }
    Component {
        id: cText
        Box {
            conf: fl.conf
            hint: fl.spec.type === "cmd" ? "command" : fl.spec.type === "list" ? "comma separated" : ""
            value: {
                if (fl.spec.type === "cmd")
                    return fl.store.clickText(fl.base, fl.spec.t.split(".")[1]);
                if (fl.spec.type === "list")
                    return Array.from(fl.value || []).join(", ");
                return fl.value === null || fl.value === undefined ? "" : String(fl.value);
            }
            onCommit: t => {
                if (fl.spec.type === "cmd")
                    fl.store.setClick(fl.base, fl.spec.t.split(".")[1], t);
                else if (fl.spec.type === "list")
                    fl.set(t.split(",").map(x => x.trim()).filter(x => x));
                else
                    fl.set(t);
            }
            onDone: fl.done()
        }
    }
    Component {
        id: cChips
        Flow {
            spacing: 4
            Repeater {
                model: fl.spec.list || []
                Btn {
                    required property var modelData
                    conf: fl.conf
                    implicitHeight: 26
                    label: modelData[1]
                    active: fl.value === modelData[0]
                    onClicked: {
                        fl.open = false;
                        fl.set(modelData[0]);
                    }
                }
            }
        }
    }
    Component {
        id: cPick
        ColorPick {
            value: fl.value ? fl.value : "#ffffff"
            onPicked: c => fl.set(c)
        }
    }
    Component {
        id: cFonts
        ListView {
            implicitHeight: 170
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: [""].concat(Qt.fontFamilies())
            Component.onCompleted: positionViewAtIndex(Math.max(0, model.indexOf(fl.value)), ListView.Center)
            delegate: Rectangle {
                id: fd
                required property string modelData
                width: ListView.view.width
                height: 26
                radius: 8
                color: fl.value === modelData ? fl.conf.cAccent : fl.conf.alpha(fl.conf.cCard, fma.containsMouse ? 1 : 0)
                Text {
                    anchors {
                        fill: parent
                        leftMargin: 8
                        rightMargin: 8
                    }
                    verticalAlignment: Text.AlignVCenter
                    text: fd.modelData || "default"
                    elide: Text.ElideRight
                    color: fl.value === fd.modelData ? fl.conf.cOnAccent : fl.conf.cText
                    font.family: fd.modelData || fl.conf.textFont
                    font.pixelSize: fl.conf.fs("label", 13)
                }
                MouseArea {
                    id: fma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: fl.set(fd.modelData)
                }
            }
        }
    }
}
