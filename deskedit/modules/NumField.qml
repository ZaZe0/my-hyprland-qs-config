import QtQuick

Row {
    id: f

    required property var conf
    property real value: 0
    property real step: 1
    property real min: -99999
    property real max: 99999
    signal edited(real v)
    signal done

    spacing: 4

    function put(v) {
        f.edited(Math.round(Math.max(min, Math.min(max, v)) * 1000) / 1000);
    }

    Btn {
        conf: f.conf
        label: "−"
        implicitHeight: 26
        onClicked: f.put(f.value - f.step)
    }
    Box {
        id: box
        width: 66
        conf: f.conf
        centered: true
        value: String(Math.round(f.value * 1000) / 1000)
        onCommit: t => {
            const v = Number(t.replace(",", "."));
            if (t.trim() !== "" && isFinite(v))
                f.put(v);
        }
        onDone: f.done()
        WheelHandler {
            enabled: box.editing
            onWheel: w => {
                if (w.angleDelta.y)
                    f.put(f.value + (w.angleDelta.y > 0 ? 1 : -1) * f.step);
            }
        }
    }
    Btn {
        conf: f.conf
        label: "+"
        implicitHeight: 26
        onClicked: f.put(f.value + f.step)
    }
}
