import QtQuick

Rectangle {
    id: b

    required property var conf
    property string value: ""
    property string hint: ""
    property bool centered: false
    readonly property bool editing: input.activeFocus
    signal commit(string v)
    signal done

    implicitWidth: 120
    implicitHeight: 26
    radius: 8
    color: conf.alpha(conf.cBg, 0.9)
    border.width: editing ? 1 : 0
    border.color: conf.cAccent2
    property string shown: ""
    // + and - work while the field is focused, show the new number unless something is being typed
    onValueChanged: {
        if (!input.activeFocus || input.text === shown)
            input.text = value;
        shown = value;
    }
    Component.onCompleted: {
        input.text = value;
        shown = value;
    }

    TextInput {
        id: input
        anchors {
            fill: parent
            leftMargin: 8
            rightMargin: 8
        }
        horizontalAlignment: b.centered ? TextInput.AlignHCenter : TextInput.AlignLeft
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        selectByMouse: true
        color: b.conf.cText
        selectionColor: b.conf.cAccent
        selectedTextColor: b.conf.cOnAccent
        font.family: b.conf.textFont
        font.pixelSize: b.conf.fs("label", 13)
        onActiveFocusChanged: {
            if (activeFocus) {
                selectAll();
                return;
            }
            if (text !== b.value)
                b.commit(text);
            text = b.value;
        }
        Keys.onReturnPressed: b.done()
        Keys.onEnterPressed: b.done()
        Keys.onEscapePressed: {
            text = b.value;
            b.done();
        }
    }
    Text {
        anchors {
            left: parent.left
            leftMargin: 8
            verticalCenter: parent.verticalCenter
        }
        visible: !input.text && !input.activeFocus
        text: b.hint
        color: b.conf.cSub
        font: input.font
    }
}
