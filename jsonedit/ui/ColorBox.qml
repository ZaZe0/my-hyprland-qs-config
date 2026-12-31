import QtQuick

Row {
    id: c
    property var ed
    property string value: ""
    signal changed(string v)
    signal picked()
    spacing: 6

    Rectangle {
        width: c.ed.fs + 17
        height: width
        radius: Math.min(height / 2, c.ed.cfg.radius * 0.7)
        color: /^#([0-9a-f]{6}|[0-9a-f]{8})$/i.test(c.value) ? c.value : "transparent"
        border.width: 2
        border.color: c.ed.alpha(c.ed.cText, 0.35)
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { c.ed.drop(); c.picked(); } }
    }
    Input {
        ed: c.ed
        width: 116
        value: c.value
        onCommitted: t => {
            const x = t.trim();
            if (/^(#([0-9a-f]{6}|[0-9a-f]{8})|[a-z]\w*|)$/i.test(x)) c.changed(x);
            else { c.ed.say("A color looks like #f2b48c", true); text = value; }
        }
    }
}
