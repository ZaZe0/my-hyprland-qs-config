import QtQuick

// ‹ › move, ✕ removes
Flow {
    id: c
    property var ed
    property var value: []
    signal changed(var v)
    spacing: 6

    function move(i, d) {
        const a = value.slice(), j = i + d;
        if (j < 0 || j >= a.length) return;
        const x = a[i]; a[i] = a[j]; a[j] = x;
        changed(a);
    }

    Repeater {
        model: c.value
        Rectangle {
            id: chip
            required property int index
            required property string modelData
            width: inner.width + 16
            height: c.ed.fs + 17
            radius: Math.min(height / 2, c.ed.cfg.radius * 0.7)
            color: c.ed.alpha(c.ed.cText, 0.09)
            Row {
                id: inner
                anchors.centerIn: parent
                spacing: 7
                Repeater {
                    model: ["‹", chip.modelData, "›", "✕"]
                    Text {
                        id: part
                        required property int index
                        required property string modelData
                        readonly property bool act: index !== 1
                        visible: index === 1 || index === 3 || (index === 0 ? chip.index > 0 : chip.index < c.value.length - 1)
                        text: modelData
                        color: act ? (hov.hovered ? c.ed.cAcc : c.ed.cSub) : c.ed.cText
                        font.family: c.ed.cfg.font
                        font.pixelSize: c.ed.fs
                        HoverHandler { id: hov; enabled: part.act; cursorShape: Qt.PointingHandCursor }
                        TapHandler {
                            enabled: part.act
                            margin: 4
                            onTapped: {
                                c.ed.drop();
                                if (part.index === 3) c.changed(c.value.filter((x, i) => i !== chip.index));
                                else c.move(chip.index, part.index === 0 ? -1 : 1);
                            }
                        }
                    }
                }
            }
        }
    }
    Input {
        ed: c.ed
        width: 130
        placeholderText: "+ add"
        onCommitted: t => { if (t.trim()) c.changed(c.value.concat(t.trim())); text = ""; }
    }
}
