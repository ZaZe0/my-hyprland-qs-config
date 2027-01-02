import QtQuick

Row {
    id: n
    property var ed
    property real value: 0
    property int dec: 0
    signal changed(real v)
    spacing: 4

    // typed 2.5 into a whole number? then it is not whole anymore
    readonly property int digits: Math.max(dec, (String(value).split(".")[1] || "").length)
    readonly property real step: dec > 0 ? Math.pow(10, -dec) : 1
    property int dir: 0
    property int ticks: 0

    function bump() {
        ticks++;
        const k = ticks > 30 ? 10 : (ticks > 10 ? 5 : 1);
        changed(Number((value + dir * step * k).toFixed(digits)));
    }
    function hold(d) { dir = d; ticks = 0; bump(); rep.interval = 350; rep.start(); }

    Timer { id: rep; repeat: true; onTriggered: { interval = 60; n.bump(); } }

    Btn { ed: n.ed; text: "−"; onPressed: n.hold(-1); onReleased: rep.stop() }
    Input {
        id: box
        ed: n.ed
        width: 84
        horizontalAlignment: TextInput.AlignHCenter
        value: String(n.value)
        onCommitted: t => {
            const x = Number(t.trim().replace(",", "."));
            if (t.trim() === "" || !isFinite(x)) { n.ed.say("This one needs a number", true); text = value; }
            else n.changed(x);
        }
    }
    Btn { ed: n.ed; text: "+"; onPressed: n.hold(1); onReleased: rep.stop() }
}
