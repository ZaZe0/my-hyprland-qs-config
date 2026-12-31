import QtQuick
import QtQuick.Controls.Basic

// one line = one item of the list
TextArea {
    id: a
    property var ed
    property var value: []
    signal changed(var v)

    readonly property string joined: value.join("\n")
    onJoinedChanged: if (text !== joined) text = joined
    Component.onCompleted: text = joined
    onEditingFinished: if (text !== joined) changed(text.split("\n").filter(x => x.trim() !== ""))

    wrapMode: TextArea.WrapAnywhere
    selectByMouse: true
    padding: 10
    color: ed.cText
    selectionColor: ed.cAcc
    selectedTextColor: ed.cOn
    font.family: ed.cfg.font
    font.pixelSize: ed.fs - 1
    background: Rectangle {
        radius: a.ed.cfg.radius * 0.7
        color: a.ed.alpha("#000000", 0.22)
        border.width: 1
        border.color: a.activeFocus ? a.ed.cAcc2 : a.ed.alpha(a.ed.cText, 0.1)
    }
}
