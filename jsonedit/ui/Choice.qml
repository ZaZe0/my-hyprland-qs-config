import QtQuick
import QtQuick.Controls.Basic

// a few options stand in a row, many go to a list
Item {
    id: c
    property var ed
    property var options: []
    property string value: ""
    signal changed(string v)

    readonly property bool flat: options.length <= 4 && options.join("").length <= 30
    implicitWidth: flat ? line.width : drop.width
    implicitHeight: ed.fs + 17

    Row {
        id: line
        visible: c.flat
        spacing: 4
        Repeater {
            model: c.flat ? c.options : []
            Btn {
                required property string modelData
                ed: c.ed
                text: modelData
                on: modelData === c.value
                onClicked: c.changed(modelData)
            }
        }
    }
    Btn {
        id: drop
        ed: c.ed
        visible: !c.flat
        width: 190
        text: c.value + "  ▾"
        onClicked: pop.opened ? pop.close() : pop.open()
    }
    Popup {
        id: pop
        y: drop.height + 4
        width: drop.width
        padding: 6
        margins: 8
        focus: true
        onOpened: c.ed.menu = pop
        onClosed: if (c.ed.menu === pop) c.ed.menu = null
        background: Rectangle { color: c.ed.cfg.surface; radius: c.ed.cfg.radius * 0.8; border.width: 1; border.color: c.ed.alpha(c.ed.cfg.accent2, 0.5) }
        contentItem: Column {
            spacing: 2
            Repeater {
                model: c.options
                NavItem {
                    required property string modelData
                    ed: c.ed
                    width: pop.availableWidth
                    label: modelData
                    on: modelData === c.value
                    onClicked: { pop.close(); c.changed(modelData); }
                }
            }
        }
    }
}
