import QtQuick
import QtQuick.Shapes
import "ClockWords.js" as Words

// every look of the clock. all sizes are counted from u, which is font.size
Item {
    id: f

    required property var clock
    readonly property real u: clock.size
    width: view.width
    height: view.height

    readonly property bool line: view.sourceComponent === cText
    readonly property real slackTop: line ? capTop * 0.8 : 0
    readonly property real slackBottom: line ? Math.max(0, height - capTop - tight.height) * 0.8 : 0

    readonly property var groups: clock.seconds ? [clock.h, clock.m, clock.s] : [clock.h, clock.m]
    function two(n) {
        return n < 10 ? "0" + n : String(n);
    }

    Loader {
        id: view
        sourceComponent: ({
            stack: cStack,
            flip: cFlip,
            digital: cDigital,
            matrix: cMatrix,
            analog: cAnalog,
            ring: cRing,
            wheel: cWheel,
            binary: cBinary,
            words: cWords
        })[f.clock.style] || cText
    }

    component Glyph: Text {
        property real k: 1
        color: f.clock.mainColor
        font.family: f.clock.family
        font.pixelSize: Math.max(1, Math.round(f.u * k))
        font.bold: f.clock.bold
        font.italic: f.clock.italic
        font.letterSpacing: f.clock.spacing * f.u * k
    }
    FontMetrics {
        id: fm
        font.family: f.clock.family
        font.pixelSize: Math.max(1, Math.round(f.u))
        font.bold: f.clock.bold
        font.italic: f.clock.italic
    }
    readonly property rect tight: fm.tightBoundingRect("0123456789")
    readonly property real capTop: fm.ascent + tight.y
    readonly property real digitW: {
        let w = 0;
        for (let i = 0; i < 10; i++)
            w = Math.max(w, fm.advanceWidth(String(i)));
        return w;
    }

    component Digits: Item {
        property alias text: numText.text
        property alias color: numText.color
        property real k: 1
        implicitWidth: numText.implicitWidth
        implicitHeight: f.tight.height * k
        Glyph {
            id: numText
            k: parent.k
            y: -f.capTop * parent.k
        }
    }

    Component {
        id: cText
        Item {
            readonly property bool byChar: f.clock.steady || f.clock.blink
            readonly property string str: Qt.formatDateTime(f.clock.now, f.clock.format)
            implicitWidth: byChar ? cells.implicitWidth : label.implicitWidth
            implicitHeight: label.implicitHeight
            Glyph {
                id: label
                visible: !parent.byChar
                text: parent.str
            }
            Row {
                id: cells
                visible: parent.byChar
                Repeater {
                    model: cells.parent.byChar ? cells.parent.str.length : 0
                    Item {
                        required property int index
                        readonly property string ch: cells.parent.str[index] || ""
                        width: f.clock.steady && /[0-9]/.test(ch) ? f.digitW + f.clock.spacing * f.u : one.implicitWidth
                        height: one.implicitHeight
                        Glyph {
                            id: one
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: parent.ch
                            opacity: text === ":" ? f.clock.colonAlpha : 1
                        }
                    }
                }
            }
        }
    }

    Component {
        id: cStack
        Column {
            spacing: f.u * 0.12
            Digits {
                anchors.horizontalCenter: parent.horizontalCenter
                text: f.two(f.clock.h)
            }
            Digits {
                anchors.horizontalCenter: parent.horizontalCenter
                text: f.two(f.clock.m)
                color: f.clock.accent
            }
            Digits {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: f.clock.seconds
                k: 0.35
                text: f.two(f.clock.s)
            }
        }
    }

    component Half: Item {
        id: half
        property string text
        property bool low: false
        property real angle: 0
        property real shade: 0
        width: f.u * 1.25
        height: f.u * 0.55
        y: low ? height : 0
        clip: true
        transform: Rotation {
            origin.x: half.width / 2
            origin.y: half.low ? 0 : half.height
            axis {
                x: 1
                y: 0
                z: 0
            }
            angle: half.angle
        }
        Rectangle {
            y: half.low ? -half.height : 0
            width: half.width
            height: half.height * 2
            radius: f.u * f.clock.flipRadius
            color: Qt.lighter(f.clock.flipColor, half.low ? 1.18 : 1)
            Digits {
                anchors.centerIn: parent
                k: 0.85
                text: half.text
            }
        }
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, half.shade)
        }
    }
    // one flip card: the top half falls down and opens the new number
    component Flap: Item {
        id: flap
        property string value
        property string old: value
        property string cur: value
        property real t: 1
        implicitWidth: f.u * 1.25
        implicitHeight: f.u * 1.1
        Component.onCompleted: {
            cur = value;
            old = value;
        }
        onValueChanged: {
            if (value === cur)
                return;
            old = cur;
            cur = value;
            if (f.clock.flipMs > 0)
                turn.restart();
        }
        NumberAnimation {
            id: turn
            target: flap
            property: "t"
            from: 0
            to: 1
            duration: f.clock.flipMs
            easing.type: Easing.InOutQuad
        }
        Item {
            readonly property real edge: f.u * 0.15
            x: -edge
            y: -edge
            width: flap.width + 2 * edge
            height: flap.height + 2 * edge
            opacity: f.clock.flipAlpha
            layer.enabled: f.clock.flipAlpha < 1
            Item {
                x: parent.edge
                y: parent.edge
                width: flap.width
                height: flap.height
                Half {
                    text: flap.cur
                    visible: flap.t < 1
                }
                Half {
                    text: flap.t < 1 ? flap.old : flap.cur
                    low: true
                }
                Half {
                    text: flap.t < 1 ? flap.old : flap.cur
                    visible: flap.t < 0.5 || flap.t >= 1
                    angle: flap.t < 1 ? -180 * flap.t : 0
                    shade: flap.t < 1 ? flap.t * 0.5 : 0
                }
                Half {
                    text: flap.cur
                    low: true
                    visible: flap.t >= 0.5 && flap.t < 1
                    angle: 180 * (1 - flap.t)
                    shade: (1 - flap.t) * 0.5
                }
                Rectangle {
                    y: parent.height / 2 - height / 2
                    width: parent.width
                    height: Math.max(1, f.u * 0.012)
                    color: Qt.rgba(0, 0, 0, 0.45)
                }
            }
        }
    }
    Component {
        id: cFlip
        Row {
            spacing: f.u * 0.12
            Repeater {
                model: f.groups.length
                Flap {
                    required property int index
                    value: f.two(f.groups[index])
                }
            }
        }
    }

    // which segments are lit for 0..9
    readonly property var segOn: ["abcdef", "bc", "abged", "abgcd", "fgbc", "afgcd", "afgedc", "abc", "abcdefg", "abcdfg"]
    function segment(name, w, h, t) {
        const g = t * 0.12, mid = h / 2, q = t / 2;
        const hor = y => [[q + g, y], [t + g, y - q], [w - t - g, y - q], [w - q - g, y], [w - t - g, y + q], [t + g, y + q], [q + g, y]];
        const ver = (x, a, b) => [[x, a + g], [x + q, a + q + g], [x + q, b - q - g], [x, b - g], [x - q, b - q - g], [x - q, a + q + g], [x, a + g]];
        const p = {
            a: hor(q),
            g: hor(mid),
            d: hor(h - q),
            f: ver(q, q, mid),
            b: ver(w - q, q, mid),
            e: ver(q, mid, h - q),
            c: ver(w - q, mid, h - q)
        }[name];
        return p.map(v => Qt.point(v[0], v[1]));
    }
    Component {
        id: cDigital
        Item {
            id: dig
            readonly property real dh: f.u * 0.95
            readonly property real dw: f.u * 0.5
            readonly property real lean: dh * f.clock.digitalSlant
            readonly property real thick: Math.max(1, f.u * f.clock.digitalThick)
            implicitWidth: digRow.implicitWidth + Math.abs(lean)
            implicitHeight: dh
            Row {
                id: digRow
                spacing: f.u * 0.13
                transform: Matrix4x4 {
                    matrix: Qt.matrix4x4(1, -f.clock.digitalSlant, 0, Math.max(0, dig.lean), 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                }
                Repeater {
                    model: f.groups.length * 3 - 1
                    Item {
                        id: cell
                        required property int index
                        readonly property bool colon: index % 3 === 2
                        readonly property int digit: colon ? 0 : parseInt(f.two(f.groups[Math.floor(index / 3)])[index % 3])
                        width: colon ? dig.thick : dig.dw
                        height: dig.dh
                        Repeater {
                            model: cell.colon ? [] : ["a", "b", "c", "d", "e", "f", "g"]
                            Shape {
                                required property string modelData
                                preferredRendererType: Shape.CurveRenderer
                                opacity: f.segOn[cell.digit].indexOf(modelData) >= 0 ? 1 : f.clock.digitalGhost
                                ShapePath {
                                    strokeWidth: -1
                                    fillColor: f.clock.mainColor
                                    PathPolyline {
                                        path: f.segment(modelData, dig.dw, dig.dh, dig.thick)
                                    }
                                }
                            }
                        }
                        Repeater {
                            model: cell.colon ? [0.3, 0.7] : []
                            Rectangle {
                                required property real modelData
                                y: cell.height * modelData - height / 2
                                width: dig.thick
                                height: width
                                radius: width * 0.2
                                color: f.clock.accent
                                opacity: f.clock.colonAlpha
                            }
                        }
                    }
                }
            }
        }
    }

    // 5x7 dots, every row is 5 bits
    readonly property var dots: [
        [14, 17, 19, 21, 25, 17, 14],
        [4, 12, 4, 4, 4, 4, 14],
        [14, 17, 1, 2, 4, 8, 31],
        [31, 2, 4, 2, 1, 17, 14],
        [2, 6, 10, 18, 31, 2, 2],
        [31, 16, 30, 1, 1, 17, 14],
        [6, 8, 16, 30, 17, 17, 14],
        [31, 1, 2, 4, 8, 8, 8],
        [14, 17, 17, 14, 17, 17, 14],
        [14, 17, 17, 15, 1, 2, 12]
    ]
    Component {
        id: cMatrix
        Row {
            id: mat
            readonly property real cell: f.u / 9
            spacing: cell
            Repeater {
                model: f.groups.length * 3 - 1
                Grid {
                    id: sym
                    required property int index
                    readonly property bool colon: index % 3 === 2
                    readonly property int digit: colon ? 0 : parseInt(f.two(f.groups[Math.floor(index / 3)])[index % 3])
                    columns: colon ? 1 : 5
                    Repeater {
                        model: sym.colon ? 7 : 35
                        Item {
                            required property int index
                            readonly property bool lit: sym.colon ? index === 2 || index === 4 : (f.dots[sym.digit][Math.floor(index / 5)] >> (4 - index % 5)) & 1
                            width: mat.cell
                            height: mat.cell
                            Rectangle {
                                anchors.centerIn: parent
                                width: mat.cell * f.clock.matrixDot
                                height: width
                                radius: f.clock.matrixRound ? width / 2 : width * 0.12
                                color: sym.colon ? f.clock.accent : f.clock.mainColor
                                opacity: parent.lit ? (sym.colon ? f.clock.colonAlpha : 1) : sym.colon ? 0 : f.clock.matrixGhost
                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 180
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    component Hand: Rectangle {
        id: hand
        property real len
        property real tail: 0
        property real angle: 0
        x: parent.width / 2 - width / 2
        y: parent.height / 2 - len
        height: len + tail
        radius: width / 2
        antialiasing: true
        transform: Rotation {
            origin.x: hand.width / 2
            origin.y: hand.len
            angle: hand.angle
        }
    }
    Component {
        id: cAnalog
        Item {
            id: dial
            readonly property real d: f.u * 2.2
            readonly property var roman: ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
            property real flow: 0
            implicitWidth: d
            implicitHeight: d
            FrameAnimation {
                running: f.clock.analogSmooth && f.clock.seconds
                onTriggered: {
                    const t = new Date();
                    dial.flow = t.getSeconds() + t.getMilliseconds() / 1000;
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: f.clock.tint(f.clock.analogFace, f.clock.analogFaceAlpha)
                border.width: f.u * f.clock.analogRim
                border.color: f.clock.mainColor
                antialiasing: true
            }
            Repeater {
                model: f.clock.analogTicks === "none" ? 0 : f.clock.analogTicks === "hours" ? 12 : 60
                Item {
                    required property int index
                    readonly property bool big: f.clock.analogTicks === "hours" || index % 5 === 0
                    anchors.fill: parent
                    rotation: index * (f.clock.analogTicks === "hours" ? 30 : 6)
                    Rectangle {
                        x: parent.width / 2 - width / 2
                        y: f.u * (f.clock.analogRim + 0.05)
                        width: Math.max(1, f.u * (parent.big ? 0.028 : 0.012))
                        height: f.u * (parent.big ? 0.12 : 0.06)
                        radius: width / 2
                        color: f.clock.mainColor
                        opacity: parent.big ? 1 : 0.5
                        antialiasing: true
                    }
                }
            }
            Repeater {
                model: f.clock.analogNumbers === "none" ? 0 : 12
                Glyph {
                    required property int index
                    readonly property real a: index * Math.PI / 6
                    readonly property real rad: dial.d / 2 - f.u * (f.clock.analogTicks === "none" ? 0.2 : 0.32)
                    visible: f.clock.analogNumbers !== "four" || index % 3 === 0
                    k: f.clock.analogNumbers === "roman" ? 0.16 : 0.2
                    text: f.clock.analogNumbers === "roman" ? dial.roman[index] : index || 12
                    x: dial.d / 2 + Math.sin(a) * rad - width / 2
                    y: dial.d / 2 - Math.cos(a) * rad - height / 2
                }
            }
            Hand {
                width: f.u * 0.07 * f.clock.analogHands
                len: f.u * 0.55
                tail: f.u * 0.1
                color: f.clock.mainColor
                angle: (f.clock.h24 % 12 + f.clock.m / 60) * 30
            }
            Hand {
                width: f.u * 0.045 * f.clock.analogHands
                len: f.u * 0.84
                tail: f.u * 0.12
                color: f.clock.mainColor
                angle: (f.clock.m + (f.clock.seconds ? f.clock.s / 60 : 0)) * 6
            }
            Hand {
                visible: f.clock.seconds
                width: Math.max(1, f.u * 0.02 * f.clock.analogHands)
                len: f.u * 0.92
                tail: f.u * 0.2
                color: f.clock.accent
                angle: f.clock.analogSmooth ? dial.flow * 6 : f.clock.s * 6
                Behavior on angle {
                    enabled: !f.clock.analogSmooth
                    RotationAnimation {
                        duration: 180
                        direction: RotationAnimation.Shortest
                        easing.type: Easing.OutBack
                    }
                }
            }
            Rectangle {
                anchors.centerIn: parent
                width: f.u * 0.11
                height: width
                radius: width / 2
                color: f.clock.accent
                antialiasing: true
            }
        }
    }

    Component {
        id: cRing
        Item {
            id: rings
            readonly property real d: f.u * 2.4
            readonly property real line: Math.max(1, f.u * f.clock.ringWidth)
            readonly property var parts: (f.clock.seconds ? [
                {
                    v: f.clock.s / 60,
                    c: f.clock.accent,
                    a: 0.6
                }
            ] : []).concat([
                {
                    v: (f.clock.m + f.clock.s / 60) / 60,
                    c: f.clock.mainColor,
                    a: 1
                },
                {
                    v: (f.clock.h24 % 12 + f.clock.m / 60) / 12,
                    c: f.clock.accent,
                    a: 1
                }
            ])
            implicitWidth: d
            implicitHeight: d
            Repeater {
                model: rings.parts.length
                Shape {
                    id: arc
                    required property int index
                    readonly property var part: rings.parts[index] || ({
                        v: 0,
                        c: "#ffffff",
                        a: 1
                    })
                    readonly property real rad: rings.d / 2 - rings.line / 2 - index * (rings.line + f.u * f.clock.ringGap)
                    property real v: part.v
                    Behavior on v {
                        NumberAnimation {
                            duration: 400
                            easing.type: Easing.OutCubic
                        }
                    }
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: "transparent"
                        strokeWidth: rings.line
                        strokeColor: f.clock.tint(arc.part.c, f.clock.ringTrack)
                        PathAngleArc {
                            centerX: rings.d / 2
                            centerY: rings.d / 2
                            radiusX: Math.max(1, arc.rad)
                            radiusY: Math.max(1, arc.rad)
                            startAngle: -90
                            sweepAngle: 360
                        }
                    }
                    ShapePath {
                        fillColor: "transparent"
                        strokeWidth: rings.line
                        strokeColor: f.clock.tint(arc.part.c, arc.part.a)
                        capStyle: ShapePath.RoundCap
                        PathAngleArc {
                            centerX: rings.d / 2
                            centerY: rings.d / 2
                            radiusX: Math.max(1, arc.rad)
                            radiusY: Math.max(1, arc.rad)
                            startAngle: -90
                            sweepAngle: Math.max(0.01, 360 * arc.v)
                        }
                    }
                }
            }
            Glyph {
                anchors.centerIn: parent
                visible: f.clock.ringTime
                k: 0.5
                text: f.two(f.clock.h) + ":" + f.two(f.clock.m)
            }
        }
    }

    // after 59 it rolls on to 00, not all the way back
    component Drum: Item {
        id: drum
        property int value
        property int count: 60
        property int first: 0
        property real pos: 0
        property real goal: 0
        readonly property real row: f.u * 0.8
        implicitWidth: f.digitW * 2 * 0.9 + f.u * 0.1
        implicitHeight: row * 2.7
        clip: true
        function reset() {
            roll.stop();
            goal = value - first;
            pos = goal;
        }
        Component.onCompleted: reset()
        // 12 or 24 hours
        onFirstChanged: reset()
        onCountChanged: reset()
        onValueChanged: {
            const step = ((value - first - goal) % count + count) % count;
            goal += step > count / 2 ? step - count : step;
            if (f.clock.wheelMs > 0)
                roll.restart();
            else
                pos = goal;
        }
        NumberAnimation {
            id: roll
            target: drum
            property: "pos"
            to: drum.goal
            duration: f.clock.wheelMs
            easing.type: Easing.InOutCubic
        }
        Repeater {
            model: 5
            Digits {
                required property int index
                readonly property real off: Math.round(drum.pos) + index - 2 - drum.pos
                readonly property real far: Math.min(1, Math.abs(off))
                readonly property int n: ((Math.round(drum.pos) + index - 2) % drum.count + drum.count) % drum.count + drum.first
                k: 0.9
                text: f.two(n)
                x: (drum.width - width) / 2
                y: drum.height / 2 + off * drum.row - height / 2
                scale: 1 + (f.clock.wheelScale - 1) * far
                opacity: (1 + (f.clock.wheelSide - 1) * far) * Math.max(0, Math.min(1, 2 - Math.abs(off)))
            }
        }
    }
    Component {
        id: cWheel
        Row {
            Repeater {
                model: f.groups.length * 2 - 1
                Item {
                    id: col
                    required property int index
                    readonly property int g: index / 2
                    implicitWidth: index % 2 ? f.u * 0.3 : drumBox.implicitWidth
                    implicitHeight: drumBox.implicitHeight
                    Drum {
                        id: drumBox
                        visible: col.index % 2 === 0
                        value: f.groups[col.g] || 0
                        count: col.g ? 60 : f.clock.hours24 ? 24 : 12
                        first: col.g || f.clock.hours24 ? 0 : 1
                    }
                    Repeater {
                        model: col.index % 2 ? [-0.14, 0.14] : []
                        Rectangle {
                            required property real modelData
                            x: (col.width - width) / 2
                            y: col.height / 2 + f.u * modelData - height / 2
                            width: f.u * 0.1
                            height: width
                            radius: width / 2
                            color: f.clock.accent
                            opacity: f.clock.colonAlpha
                        }
                    }
                }
            }
        }
    }

    Component {
        id: cBinary
        Row {
            id: bin
            readonly property real cell: f.u * 0.34
            spacing: f.u * 0.3
            Repeater {
                model: f.groups.length
                Row {
                    id: pair
                    required property int index
                    readonly property string str: f.two(f.groups[index] || 0)
                    spacing: f.u * 0.11
                    Repeater {
                        model: 2
                        Column {
                            id: bits
                            required property int index
                            readonly property int digit: parseInt(pair.str[index])
                            spacing: f.u * 0.11
                            Repeater {
                                model: 4
                                Rectangle {
                                    required property int index
                                    width: bin.cell
                                    height: width
                                    radius: width * f.clock.binaryRadius
                                    color: pair.index % 2 ? f.clock.accent : f.clock.mainColor
                                    opacity: (bits.digit >> (3 - index)) & 1 ? 1 : f.clock.binaryOff
                                    Behavior on opacity {
                                        NumberAnimation {
                                            duration: 200
                                        }
                                    }
                                }
                            }
                            Digits {
                                visible: f.clock.binaryDigits
                                anchors.horizontalCenter: parent.horizontalCenter
                                k: 0.24
                                text: bits.digit
                                opacity: 0.7
                            }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: cWords
        Column {
            id: wordCol
            readonly property var two: Words.lines(f.clock.h, f.clock.m, f.clock.wordsMode)
            readonly property real wide: Math.max(w1.implicitWidth, w2.implicitWidth)
            function say(t) {
                return f.clock.wordsUpper ? t.toUpperCase() : t;
            }
            function place(w) {
                return f.clock.wordsAlign === "left" ? 0 : f.clock.wordsAlign === "right" ? wide - w : (wide - w) / 2;
            }
            spacing: -f.u * 0.06
            Item {
                width: wordCol.wide
                height: w1.implicitHeight
                Glyph {
                    id: w1
                    x: wordCol.place(width)
                    k: 0.5
                    text: wordCol.say(wordCol.two[0])
                }
            }
            Item {
                width: wordCol.wide
                height: w2.implicitHeight
                Glyph {
                    id: w2
                    x: wordCol.place(width)
                    k: 0.5
                    text: wordCol.say(wordCol.two[1])
                    color: f.clock.accent
                }
            }
        }
    }
}
