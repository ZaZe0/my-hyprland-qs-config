import Quickshell
import QtQuick
import QtQuick.Effects

// settings.json -> clock
Item {
    id: root

    required property var cfg
    required property var parallax

    function opt(g, k, d) {
        const s = g === "" ? cfg : cfg[g];
        return (s && s[k] !== undefined) ? s[k] : d;
    }
    function fontOpt(k, d) {
        return opt("font", k, d);
    }
    function tint(c, a) {
        const q = Qt.color(c);
        return Qt.rgba(q.r, q.g, q.b, q.a * a);
    }

    readonly property string style: opt("", "style", "text")
    readonly property string format: opt("", "format", "hh:mm")
    readonly property bool seconds: opt("", "seconds", true)
    readonly property bool hours24: opt("", "hours24", true)
    readonly property bool blink: opt("", "blink", false)
    readonly property color mainColor: opt("", "color", "#ffffff")
    readonly property color accent: opt("", "accent", "#c98d92")
    readonly property bool centered: opt("", "anchor", "top-left") === "center"

    readonly property string family: opt("font", "family", "")
    readonly property real size: Math.max(4, opt("font", "size", 120))
    readonly property bool bold: opt("font", "bold", true)
    readonly property bool italic: opt("font", "italic", false)
    readonly property real spacing: opt("font", "spacing", 0)
    readonly property bool steady: opt("font", "steady", false)

    readonly property bool dateShow: opt("date", "show", false)
    readonly property string dateFormat: opt("date", "format", "dddd, d MMMM")
    readonly property real dateSize: opt("date", "size", 0.2)
    readonly property real dateGap: opt("date", "gap", 0.08)
    readonly property string datePos: opt("date", "position", "bottom")
    readonly property string dateAlign: opt("date", "align", "center")
    readonly property string dateColor: opt("date", "color", "")
    readonly property real dateAlpha: opt("date", "alpha", 0.8)
    readonly property bool dateUpper: opt("date", "uppercase", false)
    readonly property string dateLocale: opt("date", "locale", "")

    readonly property string effect: opt("effect", "type", "none")
    readonly property color effectColor: opt("effect", "color", "#000000")
    readonly property real effectAlpha: opt("effect", "alpha", 0.6)
    readonly property real effectSize: opt("effect", "size", 24)

    readonly property color backColor: opt("background", "color", "#16223d")
    readonly property real backAlpha: opt("background", "alpha", 0)
    readonly property real backRadius: opt("background", "radius", 28)
    readonly property real backPadding: opt("background", "padding", 0.2)
    readonly property real backBorder: opt("background", "borderWidth", 0)
    readonly property color backBorderColor: opt("background", "borderColor", "#8fa4d4")
    readonly property real backBorderAlpha: opt("background", "borderAlpha", 0.3)

    readonly property string analogNumbers: opt("analog", "numbers", "none")
    readonly property string analogTicks: opt("analog", "ticks", "all")
    readonly property bool analogSmooth: opt("analog", "smooth", false)
    readonly property real analogRim: opt("analog", "rim", 0.02)
    readonly property real analogHands: opt("analog", "hands", 1)
    readonly property color analogFace: opt("analog", "faceColor", "#16223d")
    readonly property real analogFaceAlpha: opt("analog", "faceAlpha", 0.25)

    readonly property color flipColor: opt("flip", "cardColor", "#16223d")
    readonly property real flipAlpha: opt("flip", "cardAlpha", 0.95)
    readonly property real flipRadius: opt("flip", "radius", 0.1)
    readonly property int flipMs: opt("flip", "flipMs", 600)

    readonly property real digitalGhost: opt("digital", "ghostAlpha", 0.08)
    readonly property real digitalThick: opt("digital", "thick", 0.11)
    readonly property real digitalSlant: opt("digital", "slant", 0.08)

    readonly property real matrixGhost: opt("matrix", "ghostAlpha", 0.08)
    readonly property real matrixDot: opt("matrix", "dot", 0.8)
    readonly property bool matrixRound: opt("matrix", "round", true)

    readonly property real ringWidth: opt("ring", "width", 0.09)
    readonly property real ringGap: opt("ring", "gap", 0.05)
    readonly property real ringTrack: opt("ring", "trackAlpha", 0.15)
    readonly property bool ringTime: opt("ring", "time", true)

    readonly property real wheelSide: opt("wheel", "sideAlpha", 0.25)
    readonly property real wheelScale: opt("wheel", "sideScale", 0.7)
    readonly property int wheelMs: opt("wheel", "rollMs", 500)

    readonly property real binaryOff: opt("binary", "offAlpha", 0.12)
    readonly property real binaryRadius: opt("binary", "corner", 0.5)
    readonly property bool binaryDigits: opt("binary", "digits", true)

    readonly property string wordsMode: opt("words", "form", "talk")
    readonly property string wordsAlign: opt("words", "align", "center")
    readonly property bool wordsUpper: opt("words", "uppercase", false)

    SystemClock {
        id: clock
        precision: root.ticking ? SystemClock.Seconds : SystemClock.Minutes
    }
    readonly property bool ticking: blink || (style === "text" ? /s/.test(format) : style !== "words" && seconds)
    readonly property date now: clock.date
    readonly property int h24: now.getHours()
    readonly property int h: hours24 ? h24 : (h24 % 12 || 12)
    readonly property int m: now.getMinutes()
    readonly property int s: now.getSeconds()
    readonly property real colonAlpha: blink && s % 2 ? 0.15 : 1

    z: parallax.zOf(cfg)
    readonly property real depth: parallax.depthOf(cfg)
    readonly property real pad: backAlpha > 0 || backBorder > 0 ? backPadding * size : 0
    readonly property real dateRoom: {
        if (!dateShow || dateH <= 0)
            return 0;
        return dateH + dateGap * size - (datePos === "top" ? faces.slackTop : faces.slackBottom);
    }

    width: Math.max(faces.width, dateShow ? dateW : 0) + 2 * pad
    height: faces.height + dateRoom + 2 * pad
    x: opt("", "x", 0) - (centered ? width / 2 : 0)
    y: opt("", "y", 0) - (centered ? height / 2 : 0)
    opacity: opt("", "opacity", 1)
    transform: Translate {
        x: root.parallax.dx(root.depth)
        y: root.parallax.dy(root.depth)
    }

    Rectangle {
        anchors.fill: parent
        visible: root.pad > 0 || root.backAlpha > 0 || root.backBorder > 0
        radius: Math.min(root.backRadius, height / 2)
        color: root.tint(root.backColor, root.backAlpha)
        border.width: root.backBorder
        border.color: root.tint(root.backBorderColor, root.backBorderAlpha)
    }

    Item {
        anchors.fill: parent
        layer.enabled: root.effect !== "none"
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: root.effectColor
            shadowOpacity: root.effectAlpha
            shadowBlur: 1
            blurMax: Math.max(2, Math.min(64, root.effectSize))
            shadowHorizontalOffset: 0
            shadowVerticalOffset: root.effect === "shadow" ? root.effectSize / 4 : 0
        }

        ClockFaces {
            id: faces
            clock: root
            x: (parent.width - width) / 2
            y: root.pad + (root.datePos === "top" ? root.dateRoom : 0)
        }
        // small text made before the big one makes the digits fatter. Qt, why
        Loader {
            id: dateText
            active: root.dateShow && root.dateReady
            x: {
                if (root.dateAlign === "left")
                    return root.pad;
                return root.dateAlign === "right" ? parent.width - width - root.pad : (parent.width - width) / 2;
            }
            y: root.datePos === "top" ? root.pad : parent.height - height - root.pad
            sourceComponent: Text {
                onImplicitWidthChanged: root.dateW = implicitWidth
                onImplicitHeightChanged: root.dateH = implicitHeight
                text: {
                    const t = root.now.toLocaleString(root.dateLocale ? Qt.locale(root.dateLocale) : Qt.locale(), root.dateFormat);
                    return root.dateUpper ? t.toUpperCase() : t;
                }
                color: root.tint(root.dateColor || root.mainColor, root.dateAlpha)
                font.family: root.family
                font.pixelSize: Math.max(1, Math.round(root.size * root.dateSize))
                font.bold: root.bold
                font.italic: root.italic
            }
        }
    }
    property bool dateReady: false
    property real dateW: 0
    property real dateH: 0
    Timer {
        interval: 50
        running: true
        onTriggered: root.dateReady = true
    }
}
