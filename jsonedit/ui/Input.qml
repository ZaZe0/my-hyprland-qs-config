import QtQuick
import QtQuick.Controls.Basic

TextField {
    id: f
    property var ed
    property string value: ""
    signal committed(string t)

    implicitHeight: ed.fs + 17
    leftPadding: 10
    rightPadding: 10
    topPadding: 0
    bottomPadding: 0
    verticalAlignment: TextInput.AlignVCenter
    selectByMouse: true
    color: ed.cText
    placeholderTextColor: ed.cSub
    selectionColor: ed.cAcc
    selectedTextColor: ed.cOn
    font.family: ed.cfg.font
    font.pixelSize: ed.fs
    background: Rectangle {
        radius: Math.min(height / 2, f.ed.cfg.radius * 0.7)
        color: f.ed.alpha("#000000", 0.22)
        border.width: 1
        border.color: f.activeFocus ? f.ed.cAcc2 : f.ed.alpha(f.ed.cText, 0.1)
    }

    function sync() { if (text !== value) text = value; if (!activeFocus) cursorPosition = 0; }
    onValueChanged: sync()
    Component.onCompleted: if (value) sync()
    onAccepted: ed.drop()
    onEditingFinished: if (text !== value) { committed(text); }
    onActiveFocusChanged: if (!activeFocus) cursorPosition = 0
}
