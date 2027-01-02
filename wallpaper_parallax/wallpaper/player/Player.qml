import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import "PlayerLayout.js" as Places

// settings.json -> player
Item {
    id: root

    required property var cfg
    required property var parallax
    property bool demo: false
    property bool showAll: false

    function opt(g, k, d) {
        const o = g === "" ? cfg : cfg[g];
        return (o !== undefined && o !== null && o[k] !== undefined) ? o[k] : d;
    }

    function tint(c, a) {
        const col = Qt.color(c);
        return Qt.rgba(col.r, col.g, col.b, a);
    }

    property real playerX: opt("", "x", 0)
    property real playerY: opt("", "y", 0)
    property real playerW: opt("", "width", 200)
    property real playerH: opt("", "height", 350)

    property string style: opt("", "style", "card")
    function part(key, d) {
        const p = cfg.place ? cfg.place[style] : undefined;
        return p && typeof p[key] === "number" ? p[key] : d;
    }
    readonly property bool canCollapse: collapseEnabled && style !== "bar" && style !== "minimal"
    property real discSpin: opt("disc", "spinSec", 4)
    property string discColor: opt("disc", "color", "#15151c")
    property string progressStyle: opt("progress", "style", "line")
    property int progressSegments: opt("progress", "segments", 28)
    property string textAlign: opt("text", "align", "auto")
    property bool marquee: opt("text", "marquee", false)
    property bool showTitle: opt("show", "title", true)
    property bool showArtist: opt("show", "artist", true)
    property bool showProgress: opt("show", "progress", true)
    property bool showButtons: opt("show", "buttons", true)
    property bool showExtra: opt("show", "extra", false)
    property bool showBackground: opt("show", "background", true)
    property bool fromCover: opt("colors", "fromCover", false)
    property real backdrop: opt("colors", "backdrop", 0)

    FontMetrics {
        id: titleFm
        font.family: root.fontFamily || Qt.application.font.family
        font.pixelSize: root.titleSize
        font.bold: true
    }
    FontMetrics {
        id: artistFm
        font.family: root.fontFamily || Qt.application.font.family
        font.pixelSize: root.artistSize
    }
    readonly property var metrics: ({
        m: coverMargin,
        th: Math.ceil(titleFm.height),
        ah: Math.ceil(artistFm.height),
        play: playButtonSize,
        bottom: buttonsBottomMargin,
        cover: showCover,
        title: showTitle,
        artist: showArtist,
        time: showTime,
        r: cardRadius,
        cr: coverRadius,
        vh: volumeHeight,
        vm: volumeMargin,
        hide: hideButtonSize,
        smallBottom: compactButtonsBottomMargin,
        smallPlay: compactPlayButtonSize
    })
    readonly property var full: Places.layout(style, playerW, playerH, metrics)
    readonly property var small: Places.compact(playerW, collapsedHeight, metrics)

    function parts() {
        let c = null;
        for (let i = 0; i < cards.count && !c; i++) {
            const k = cards.itemAt(i);
            if (k && k.visible)
                c = k;
        }
        if (!c)
            return {};
        const f = full, o = {}, put = (n, x, y, w, h) => {
            o[n] = [c.x + x, c.y + y, w, h];
        };
        if (showCover && f.cover.w > 0)
            put("cover", f.cover.x, f.cover.y, f.cover.w, f.cover.h);
        if (showTitle || showArtist)
            put("info", f.info.x, f.info.y, f.info.w, Places.infoH(metrics, f.info.k));
        if (showProgress && !f.ring)
            put("progress", f.progress.x, f.progress.y, f.progress.w, 14);
        if (showTime)
            put("time", f.time.x, f.time.y, f.time.w, 14);
        if (showButtons)
            put("buttons", f.buttons.x - f.buttons.al * c.rowW, f.buttons.cy - c.rowH / 2, c.rowW, c.rowH);
        if (volumeShow)
            put("volume", f.volume.x, f.volume.y, f.volume.w, volumeHeight);
        return o;
    }

    property string stackDirection: opt("stack", "direction", "right")
    property bool dedupe: opt("stack", "dedupe", true)
    property var ignore: opt("stack", "ignore", [])
    property bool hideStopped: opt("stack", "hideStopped", true)
    property real stackSpacing: opt("stack", "spacing", 20)
    property int maxCards: opt("stack", "maxCards", 0)
    property bool hideWhenIdle: opt("stack", "hideWhenIdle", false)
    property bool stackBoth: stackDirection === "both-horizontal" || stackDirection === "both-vertical"
    property bool stackHoriz: stackDirection === "right" || stackDirection === "left" || stackDirection === "both-horizontal"
    property int stackSign: {
        if (stackDirection === "right" || stackDirection === "down")
            return 1;
        return stackDirection === "left" || stackDirection === "up" ? -1 : 0;
    }

    property bool showCover: opt("show", "cover", true)
    property bool showTime: opt("show", "time", true)

    property string cBg: opt("colors", "background", "#ffffff")
    property real aBg: opt("colors", "backgroundAlpha", 0.08)
    property string cBorder: opt("colors", "border", "#ffffff")
    property real aBorder: opt("colors", "borderAlpha", 0.28)
    property string cText: opt("colors", "text", "#ffffff")
    property real aTitle: opt("colors", "titleAlpha", 1.0)
    property real aArtist: opt("colors", "artistAlpha", 0.65)
    property real aTime: opt("colors", "timeAlpha", 0.55)
    property string cCover: opt("colors", "cover", "#ffffff")
    property real aCover: opt("colors", "coverAlpha", 0.10)
    property string cProgress: opt("colors", "progress", "#ffffff")
    property real aProgress: opt("colors", "progressAlpha", 1.0)
    property real aProgressTrack: opt("colors", "progressTrackAlpha", 0.22)
    property string cButton: opt("colors", "button", "#ffffff")
    property real aButton: opt("colors", "buttonAlpha", 0.14)
    property real aButtonBorder: opt("colors", "buttonBorderAlpha", 0.3)
    property string cIcon: opt("colors", "icon", "#ffffff")
    property real aIcon: opt("colors", "iconAlpha", 1.0)

    property real cardRadius: opt("sizes", "cardRadius", 28)
    property real borderWidth: opt("sizes", "borderWidth", 1)
    property real coverMargin: opt("sizes", "coverMargin", 24)
    property real coverRadius: opt("sizes", "coverRadius", 18)
    property int titleSize: opt("sizes", "titleSize", 16)
    property int artistSize: opt("sizes", "artistSize", 13)
    property int timeSize: opt("sizes", "timeSize", 11)
    property int iconSize: opt("sizes", "iconSize", 26)
    property int playIconSize: opt("sizes", "playIconSize", 24)
    property real playButtonSize: opt("sizes", "playButtonSize", 54)
    property real progressHeight: opt("sizes", "progressHeight", 4)
    property real seekKnobSize: opt("sizes", "seekKnobSize", 12)
    property real buttonSpacing: opt("sizes", "buttonSpacing", 22)
    property real buttonsBottomMargin: opt("sizes", "buttonsBottomMargin", 18)
    property int idleIconSize: opt("sizes", "idleIconSize", 90)
    property int idleTextSize: opt("sizes", "idleTextSize", 16)

    property bool volumeShow: opt("volume", "enabled", true)
    property bool volumeAlways: opt("volume", "alwaysVisible", false)
    property bool volumeWheel: opt("volume", "wheel", true)
    property real volumeStep: opt("volume", "wheelStep", 0.05)
    property real volumeHeight: opt("volume", "height", 28)
    property real volumeMargin: opt("volume", "margin", 10)
    property string cVolumeBg: opt("volume", "background", "#000000")
    property real aVolumeBg: opt("volume", "backgroundAlpha", 0.45)

    property bool collapseEnabled: opt("collapse", "enabled", true)
    property bool newCardCollapsed: opt("collapse", "startCollapsed", false)
    property real collapsedHeight: opt("collapse", "height", 96)
    property real hideButtonSize: opt("collapse", "hideButtonSize", 24)
    property bool hideButtonAlways: opt("collapse", "hideButtonAlwaysVisible", false)
    property string hideIcon: opt("collapse", "hideIcon", "−")
    property string expandIcon: opt("collapse", "expandIcon", "+")
    property int holdAllMs: opt("collapse", "holdAllMs", 2000)
    property int compactIconSize: opt("collapse", "iconSize", 18)
    property real compactPlayButtonSize: opt("collapse", "playButtonSize", 28)
    property int compactPlayIconSize: opt("collapse", "playIconSize", 14)
    property real compactButtonsBottomMargin: opt("collapse", "buttonsBottomMargin", 8)
    signal setAllCollapsed(bool value)

    property bool keepPausedOnSkip: opt("behavior", "keepPausedOnSkip", true)

    property int pollMs: opt("timing", "pollMs", 1000)

    property string fontFamily: opt("text", "fontFamily", "")
    property string idleText: opt("text", "idleText", "Nothing is playing")
    property string idleIcon: opt("text", "idleIcon", "♪")
    property string coverPlaceholder: opt("text", "coverPlaceholder", "♪")
    property string unknownTrackText: opt("text", "unknownTrack", "Unknown track")

    property bool animOn: opt("animation", "enabled", true)
    property int appearMs: animOn ? opt("animation", "appearMs", 500) : 0
    property int collapseMs: animOn ? opt("animation", "collapseMs", 350) : 0
    property int fadeMs: animOn ? opt("animation", "fadeMs", 300) : 0
    property int trackChangeMs: animOn ? opt("animation", "trackChangeMs", 260) : 0
    property real trackSlidePx: opt("animation", "trackSlidePx", 40)
    property int buttonAnimMs: animOn ? opt("animation", "buttonAnimMs", 180) : 0
    property real hoverScale: animOn ? opt("animation", "hoverScale", 1.12) : 1
    property real pressScale: animOn ? opt("animation", "pressScale", 0.86) : 1
    property int progressAnimMs: animOn ? opt("animation", "progressAnimMs", 1000) : 0
    property bool idlePulse: animOn && opt("animation", "idlePulse", true)

    function score(p) {
        return (p.trackArtist ? 2 : 0) + (p.trackArtUrl ? 1 : 0);
    }

    function isIgnored(p) {
        if (!p || !ignore || ignore.length === 0)
            return false;
        const name = ((p.dbusName || "") + " " + (p.identity || "")).toLowerCase();
        for (let i = 0; i < ignore.length; i++)
            if (name.indexOf(String(ignore[i]).toLowerCase()) !== -1)
                return true;
        return false;
    }

    function hasPlayers() {
        const ps = Mpris.players.values;
        for (let i = 0; i < ps.length; i++)
            if (!isIgnored(ps[i]))
                return true;
        return false;
    }

    // browsers love to report the same track twice
    function isDup(p) {
        if (!p)
            return false;
        if (isIgnored(p))
            return true;
        const ps = Mpris.players.values;
        let ip = -1;
        for (let i = 0; i < ps.length; i++)
            if (ps[i] === p)
                ip = i;

        if (hideStopped && p.playbackState === MprisPlaybackState.Stopped) {
            let firstStopped = null;
            for (let i = 0; i < ps.length; i++) {
                const q = ps[i];
                if (isIgnored(q))
                    continue;
                if (q.playbackState !== MprisPlaybackState.Stopped)
                    return true;
                if (firstStopped === null)
                    firstStopped = q;
            }
            return firstStopped !== p;
        }

        if (!dedupe)
            return false;
        for (let i = 0; i < ps.length; i++) {
            const q = ps[i];
            if (q === p || isIgnored(q))
                continue;
            if (hideStopped && q.playbackState === MprisPlaybackState.Stopped)
                continue;
            const lp = p.length || 0;
            const lq = q.length || 0;
            if (lp <= 0 || lq <= 0 || Math.abs(lp - lq) > 2)
                continue;
            const sameTitle = p.trackTitle !== "" && p.trackTitle === q.trackTitle;
            const sameMoment = p.isPlaying === q.isPlaying && Math.abs(p.position - q.position) <= 5;
            if (!sameTitle && !sameMoment)
                continue;
            if (score(q) > score(p) || (score(q) === score(p) && i < ip))
                return true;
        }
        return false;
    }

    function slotOf(p) {
        if (!p)
            return 0;
        const ps = Mpris.players.values;
        let n = 0;
        for (let i = 0; i < ps.length; i++) {
            if (ps[i] === p)
                return n;
            if (!isDup(ps[i]))
                n++;
        }
        return n;
    }

    function visibleCount() {
        const ps = Mpris.players.values;
        let n = 0;
        for (let i = 0; i < ps.length; i++)
            if (!isDup(ps[i]))
                n++;
        if (maxCards > 0)
            n = Math.min(n, maxCards);
        return Math.max(1, n);
    }

    function stackOffset(slot, n) {
        if (!stackBoth)
            return slot * stackSign;
        const left = Math.floor(n / 2);
        const j = (slot === 0) ? left : (slot % 2 === 1 ? left - 1 - (slot - 1) / 2 : left + slot / 2);
        return j - (n - 1) / 2;
    }

    function fmt(sec) {
        sec = Math.max(0, Math.floor(sec || 0));
        const h = Math.floor(sec / 3600);
        const m = Math.floor((sec % 3600) / 60);
        const s = sec % 60;
        const ss = (s < 10 ? "0" : "") + s;
        return h > 0 ? h + ":" + (m < 10 ? "0" : "") + m + ":" + ss : m + ":" + ss;
    }

    z: parallax.zOf(cfg)
    readonly property real depth: parallax.depthOf(cfg)
    visible: root.demo || !(root.hideWhenIdle && !root.hasPlayers())

    x: root.playerX
    y: root.playerY
    width: root.playerW
    height: root.playerH

    transform: Translate {
        x: root.parallax.dx(root.depth)
        y: root.parallax.dy(root.depth)
    }

    Repeater {
        id: cards
        model: root.hasPlayers() ? Mpris.players : 1

        delegate: Item {
            id: card

            required property var modelData
            required property int index

            readonly property var player: (modelData !== null && typeof modelData === "object") ? modelData : null
            readonly property bool idle: (player === null || player.playbackState === MprisPlaybackState.Stopped) && !root.demo
            readonly property bool sample: root.demo && player === null
            readonly property bool playing: player !== null ? player.isPlaying : sample
            readonly property real rowW: buttons.width
            readonly property real rowH: buttons.height

            function at(part, key) {
                return root.small[part][key] + (root.full[part][key] - root.small[part][key]) * shownT;
            }
            function px(part) {
                return at(part, "x") + root.part(part + "X", 0) * shownT;
            }
            function py(part) {
                return at(part, "y") + root.part(part + "Y", 0) * shownT;
            }
            function ps(part) {
                return 1 + (root.part(part + "Size", 1) - 1) * shownT;
            }

            readonly property real posFrac: {
                if (seeking)
                    return seekFrac;
                if (sample)
                    return 0.4;
                return player && player.length > 0 ? Math.max(0, Math.min(1, player.position / player.length)) : 0;
            }
            function seekTo(f) {
                const p = player;
                if (!p || !p.canSeek || p.length <= 0)
                    return;
                p.position = f * p.length;
                p.positionChanged();
            }

            Loader {
                id: palette
                active: root.fromCover && card.shownArt !== ""
                sourceComponent: ColorQuantizer {
                    source: card.shownArt
                    depth: 3
                    rescaleSize: 64
                }
            }
            // the juiciest color of the cover wins
            readonly property var vivid: {
                const l = palette.item ? palette.item.colors : [];
                let best = null, top = 0.12;
                for (let i = 0; i < l.length; i++) {
                    const k = l[i].hsvSaturation * (0.3 + l[i].hsvValue);
                    if (k > top) {
                        top = k;
                        best = l[i];
                    }
                }
                return best;
            }
            readonly property color accent: vivid ? Qt.hsva(vivid.hsvHue, Math.min(0.75, vivid.hsvSaturation), Math.max(0.85, vivid.hsvValue), 1) : root.cProgress
            readonly property color back: vivid ? Qt.hsva(vivid.hsvHue, Math.min(0.7, vivid.hsvSaturation), 0.25, 1) : root.cBg

            property real appear: 0
            property string shownTitle: ""
            property string shownArtist: ""
            property string shownArt: ""
            property real trackShift: 0
            property real trackOpacity: 1
            property int slideDir: 1
            property bool seeking: false
            property real seekFrac: 0
            property bool volDragging: false
            property real volLocal: 0
            property real lastVolume: 0.5

            property bool collapsed: root.newCardCollapsed
            property real shownT: (collapsed && root.canCollapse && !root.demo) ? 0 : 1
            property real contentFade: Math.max(0, (shownT - 0.3) / 0.7)
            Behavior on shownT {
                NumberAnimation {
                    duration: root.collapseMs
                    easing.type: Easing.InOutCubic
                }
            }

            Connections {
                target: root
                function onSetAllCollapsed(value) {
                    card.collapsed = value;
                }
            }

            property int pauseTries: 0
            function skip(forward) {
                const p = player;
                if (!p)
                    return;
                if (root.keepPausedOnSkip && !p.isPlaying) {
                    pauseTries = 0;
                    keepPausedTimer.restart();
                }
                if (forward)
                    p.next();
                else
                    p.previous();
            }
            Timer {
                id: keepPausedTimer
                interval: 100
                repeat: true
                onTriggered: {
                    card.pauseTries++;
                    if (card.player && card.player.isPlaying && card.player.canPause)
                        card.player.pause();
                    if (card.pauseTries >= 20)
                        stop();
                }
            }

            readonly property bool dup: root.isDup(player)
            readonly property int slot: root.slotOf(player)
            readonly property real off: root.stackOffset(slot, root.visibleCount())

            visible: !dup && (root.maxCards === 0 || slot < root.maxCards)
            z: -index
            width: root.playerW
            height: root.collapsedHeight + (root.playerH - root.collapsedHeight) * card.shownT

            QtObject {
                id: card_
                readonly property var ref: card
            }

            x: root.stackHoriz ? off * (width + root.stackSpacing) * appear : 0
            property real stackY: root.stackHoriz ? 0 : off * (root.playerH + root.stackSpacing) * appear
            Behavior on stackY {
                enabled: card.appear >= 1
                NumberAnimation {
                    duration: root.appearMs
                    easing.type: Easing.OutCubic
                }
            }
            y: stackY + (root.playerH - height)
            Behavior on x {
                enabled: card.appear >= 1
                NumberAnimation {
                    duration: root.appearMs
                    easing.type: Easing.OutCubic
                }
            }
            opacity: appear
            scale: 0.9 + 0.1 * appear

            NumberAnimation on appear {
                from: 0
                to: 1
                duration: root.appearMs
                easing.type: Easing.OutCubic
            }

            function sync() {
                shownTitle = player ? (player.trackTitle || "") : "";
                shownArtist = player ? (player.trackArtist || "") : "";
                shownArt = player ? (player.trackArtUrl || "") : "";
            }
            Component.onCompleted: sync()

            Connections {
                target: card.player
                ignoreUnknownSignals: true
                function onTrackTitleChanged() {
                    metaTimer.restart();
                    if (card.player)
                        card.player.positionChanged();
                }
                function onTrackArtistChanged() {
                    metaTimer.restart();
                }
                function onTrackArtUrlChanged() {
                    metaTimer.restart();
                }
                function onIsPlayingChanged() {
                    playPulse.restart();
                    if (card.player)
                        card.player.positionChanged();
                }
            }
            Timer {
                id: metaTimer
                interval: 40
                onTriggered: {
                    const p = card.player;
                    if (!p || changeAnim.running)
                        return;
                    if ((p.trackTitle || "") !== card.shownTitle || (p.trackArtist || "") !== card.shownArtist)
                        changeAnim.restart();
                    else
                        card.shownArt = p.trackArtUrl || "";
                }
            }

            SequentialAnimation {
                id: changeAnim
                ParallelAnimation {
                    NumberAnimation {
                        target: card
                        property: "trackOpacity"
                        to: 0
                        duration: root.trackChangeMs
                        easing.type: Easing.InCubic
                    }
                    NumberAnimation {
                        target: card
                        property: "trackShift"
                        to: -card.slideDir * root.trackSlidePx
                        duration: root.trackChangeMs
                        easing.type: Easing.InCubic
                    }
                }
                ScriptAction {
                    script: {
                        card.sync();
                        card.trackShift = card.slideDir * root.trackSlidePx;
                    }
                }
                ParallelAnimation {
                    NumberAnimation {
                        target: card
                        property: "trackOpacity"
                        to: 1
                        duration: root.trackChangeMs
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        target: card
                        property: "trackShift"
                        to: 0
                        duration: root.trackChangeMs
                        easing.type: Easing.OutCubic
                    }
                }
                ScriptAction {
                    script: {
                        card.slideDir = 1;
                        metaTimer.restart();
                    }
                }
            }

            SequentialAnimation {
                id: playPulse
                NumberAnimation {
                    target: playIcon
                    property: "scale"
                    to: 0.5
                    duration: root.buttonAnimMs / 2
                    easing.type: Easing.InQuad
                }
                NumberAnimation {
                    target: playIcon
                    property: "scale"
                    to: 1
                    duration: root.buttonAnimMs * 1.5
                    easing.type: Easing.OutBack
                }
            }

            Timer {
                interval: root.pollMs
                repeat: true
                running: card.player !== null && card.player.isPlaying
                onTriggered: card.player.positionChanged()
            }

            HoverHandler {
                id: cardHover
            }

            property real wheelAcc: 0
            WheelHandler {
                target: null
                enabled: root.volumeShow && root.volumeWheel && card.player !== null && card.player.volumeSupported
                onWheel: event => {
                    const d = event.angleDelta.y;
                    if (d === 0 || !card.player)
                        return;
                    card.wheelAcc += d;
                    const steps = card.wheelAcc > 0 ? Math.floor(card.wheelAcc / 120) : Math.ceil(card.wheelAcc / 120);
                    if (steps === 0)
                        return;
                    card.wheelAcc -= steps * 120;
                    card.player.volume = Math.max(0, Math.min(1, card.player.volume + steps * root.volumeStep));
                }
            }

            Rectangle {
                id: glass
                visible: root.showBackground && root.full.background
                x: card.at("body", "x")
                y: card.at("body", "y")
                width: card.at("body", "w")
                height: card.at("body", "h")
                radius: card.at("body", "r")
                color: root.tint(card.back, root.aBg)
                border.color: root.tint(root.cBorder, root.aBorder)
                border.width: root.borderWidth
            }
            Loader {
                anchors.fill: glass
                active: root.backdrop > 0 && root.full.background
                sourceComponent: ClippingRectangle {
                    radius: glass.radius
                    color: "transparent"
                    opacity: card.idle ? 0 : root.backdrop * card.trackOpacity
                    Image {
                        id: blurSrc
                        anchors.fill: parent
                        source: card.shownArt
                        sourceSize: Qt.size(96, 96)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: false
                    }
                    MultiEffect {
                        anchors.fill: parent
                        source: blurSrc
                        visible: blurSrc.status === Image.Ready
                        autoPaddingEnabled: false
                        blurEnabled: true
                        blur: 1
                        blurMax: 48
                        brightness: -0.15
                    }
                }
            }

            Rectangle {
                id: hideBtn
                z: 50
                visible: root.canCollapse && opacity > 0
                width: root.hideButtonSize
                height: width
                radius: width / 2
                x: card.at("hide", "x")
                y: card.at("hide", "y")
                color: root.tint(root.cVolumeBg, root.aVolumeBg)
                opacity: (card.collapsed || root.hideButtonAlways || cardHover.hovered) ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: root.buttonAnimMs
                    }
                }
                scale: hideMouse.pressed ? root.pressScale : (hideMouse.containsMouse ? root.hoverScale : 1)
                Behavior on scale {
                    NumberAnimation {
                        duration: root.buttonAnimMs
                        easing.type: Easing.OutBack
                    }
                }

                property real holdT: 0

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * hideBtn.holdT
                    height: width
                    radius: width / 2
                    color: root.tint(root.cIcon, 0.35)
                    visible: hideBtn.holdT > 0
                }

                NumberAnimation {
                    id: holdAnim
                    target: hideBtn
                    property: "holdT"
                    from: 0
                    to: 1
                    duration: root.holdAllMs
                }

                Text {
                    anchors.centerIn: parent
                    text: card.collapsed ? root.expandIcon : root.hideIcon
                    color: root.tint(root.cIcon, root.aIcon)
                    font.family: root.fontFamily || Qt.application.font.family
                    font.pixelSize: parent.width * 0.7
                }
                MouseArea {
                    id: hideMouse
                    property bool held: false
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    pressAndHoldInterval: root.holdAllMs

                    onPressed: {
                        held = false;
                        holdAnim.restart();
                    }
                    onPressAndHold: {
                        held = true;
                        const target = !card.collapsed;
                        root.newCardCollapsed = target;
                        root.setAllCollapsed(target);
                    }
                    onReleased: {
                        holdAnim.stop();
                        hideBtn.holdT = 0;
                    }
                    onCanceled: {
                        holdAnim.stop();
                        hideBtn.holdT = 0;
                    }
                    onClicked: if (!held)
                        card.collapsed = !card.collapsed
                }
            }

            Item {
                id: activeContent
                anchors.fill: parent
                opacity: card.idle ? 0 : 1
                visible: opacity > 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: root.fadeMs
                    }
                }

                PlayerDecor {
                    player: root
                    card: card_.ref
                    place: root.full
                    opacity: card.contentFade
                    visible: opacity > 0
                }

                ClippingRectangle {
                    id: art
                    visible: root.showCover && width > 1 && height > 1
                    x: card.px("cover")
                    y: card.py("cover")
                    width: card.at("cover", "w")
                    height: card.at("cover", "h")
                    scale: card.ps("cover")
                    radius: Math.min(card.at("cover", "r"), height / 2)
                    color: root.tint(root.cCover, root.aCover)
                    opacity: card.trackOpacity
                    transform: Translate {
                        x: card.trackShift
                    }

                    Image {
                        id: artImg
                        anchors.fill: parent
                        source: card.shownArt
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: status === Image.Ready
                    }
                    Text {
                        anchors.centerIn: parent
                        text: root.coverPlaceholder
                        color: root.tint(root.cText, 1)
                        font.family: root.fontFamily || Qt.application.font.family
                        font.pixelSize: Math.max(1, Math.min(90, art.height * 0.5))
                        visible: artImg.status !== Image.Ready
                    }
                }

                PlayerDecor {
                    over: true
                    player: root
                    card: card_.ref
                    place: root.full
                    opacity: card.contentFade
                    visible: opacity > 0
                }

                Item {
                    id: ring
                    readonly property real line: root.progressHeight * (ringMouse.hot || card.seeking ? 1.8 : 1)
                    readonly property real rad: width / 2 - 6
                    property real frac: card.posFrac
                    Behavior on frac {
                        enabled: root.progressAnimMs > 0 && !card.seeking && !changeAnim.running
                        NumberAnimation {
                            duration: root.progressAnimMs
                        }
                    }
                    visible: root.full.ring && root.showProgress && card.contentFade > 0
                    opacity: card.contentFade
                    x: root.full.body.x
                    y: root.full.body.y
                    width: root.full.body.w
                    height: root.full.body.h
                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            fillColor: "transparent"
                            strokeWidth: ring.line
                            strokeColor: root.tint(card.accent, root.aProgressTrack)
                            PathAngleArc {
                                centerX: ring.width / 2
                                centerY: ring.height / 2
                                radiusX: ring.rad
                                radiusY: ring.rad
                                startAngle: -90
                                sweepAngle: 360
                            }
                        }
                        ShapePath {
                            fillColor: "transparent"
                            strokeWidth: ring.line
                            strokeColor: root.tint(card.accent, root.aProgress)
                            capStyle: ShapePath.RoundCap
                            PathAngleArc {
                                centerX: ring.width / 2
                                centerY: ring.height / 2
                                radiusX: ring.rad
                                radiusY: ring.rad
                                startAngle: -90
                                sweepAngle: 360 * ring.frac
                            }
                        }
                    }
                    MouseArea {
                        id: ringMouse
                        property bool hot: false
                        anchors.fill: parent
                        hoverEnabled: true
                        preventStealing: true
                        cursorShape: hot ? Qt.PointingHandCursor : Qt.ArrowCursor
                        function near(m) {
                            const d = Math.hypot(m.x - width / 2, m.y - height / 2);
                            return d > ring.rad - 12 && d < ring.rad + 10;
                        }
                        function frac(m) {
                            const a = Math.atan2(m.x - width / 2, height / 2 - m.y) / (2 * Math.PI);
                            return a < 0 ? a + 1 : a;
                        }
                        onExited: hot = false
                        onPressed: m => {
                            if (!near(m) || !card.player || !card.player.canSeek || card.player.length <= 0) {
                                m.accepted = false;
                                return;
                            }
                            seekRelease.stop();
                            card.seeking = true;
                            card.seekFrac = frac(m);
                        }
                        onPositionChanged: m => {
                            if (pressed && card.seeking)
                                card.seekFrac = frac(m);
                            else
                                hot = near(m);
                        }
                        onReleased: if (card.seeking) {
                            card.seekTo(card.seekFrac);
                            seekRelease.restart();
                        }
                        onCanceled: card.seeking = false
                    }
                }

                Item {
                    id: volBox

                    readonly property bool supported: card.player !== null && card.player.volumeSupported
                    readonly property real shown: card.volDragging ? card.volLocal : (supported ? Math.min(1, card.player.volume) : card.sample ? 0.6 : 0)

                    visible: root.volumeShow && (supported || card.sample) && opacity > 0
                    x: root.full.volume.x + root.part("volumeX", 0)
                    y: root.full.volume.y + root.part("volumeY", 0)
                    width: root.full.volume.w
                    scale: root.part("volumeSize", 1)
                    height: root.volumeHeight
                    opacity: ((root.volumeAlways || root.showAll || cardHover.hovered || card.volDragging) ? 1 : 0) * card.contentFade
                    Behavior on opacity {
                        NumberAnimation {
                            duration: root.buttonAnimMs
                        }
                    }

                    Timer {
                        id: volRelease
                        interval: 300
                        onTriggered: card.volDragging = false
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: height / 2
                        color: root.tint(root.cVolumeBg, root.aVolumeBg)
                    }

                    Text {
                        id: volIcon
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: volBox.shown <= 0 ? "󰖁" : (volBox.shown < 0.34 ? "󰕿" : (volBox.shown < 0.67 ? "󰖀" : "󰕾"))
                        color: root.tint(root.cIcon, root.aIcon)
                        font.pixelSize: root.volumeHeight * 0.5
                        scale: volIconMouse.pressed ? root.pressScale : (volIconMouse.containsMouse ? root.hoverScale : 1)
                        Behavior on scale {
                            NumberAnimation {
                                duration: root.buttonAnimMs
                                easing.type: Easing.OutBack
                            }
                        }

                        MouseArea {
                            id: volIconMouse
                            anchors.fill: parent
                            anchors.margins: -6
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                const p = card.player;
                                if (!p)
                                    return;
                                if (p.volume > 0) {
                                    card.lastVolume = p.volume;
                                    p.volume = 0;
                                } else
                                    p.volume = card.lastVolume > 0 ? card.lastVolume : 0.5;
                            }
                        }
                    }

                    Item {
                        anchors.left: volIcon.right
                        anchors.leftMargin: 8
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom

                        Rectangle {
                            id: volTrack
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: root.progressHeight
                            radius: height / 2
                            color: root.tint(card.accent, root.aProgressTrack)

                            Rectangle {
                                id: volFill
                                height: parent.height
                                radius: height / 2
                                color: root.tint(card.accent, root.aProgress)
                                width: parent.width * volBox.shown
                            }
                            Rectangle {
                                width: root.seekKnobSize
                                height: width
                                radius: width / 2
                                color: root.tint(card.accent, 1)
                                anchors.verticalCenter: parent.verticalCenter
                                x: volFill.width - width / 2
                                scale: card.volDragging ? 1.3 : (volMouse.containsMouse ? 1.1 : 0.8)
                                Behavior on scale {
                                    NumberAnimation {
                                        duration: root.buttonAnimMs
                                        easing.type: Easing.OutBack
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: volMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            preventStealing: true
                            cursorShape: Qt.PointingHandCursor

                            function setFrac(mx) {
                                const f = Math.max(0, Math.min(1, mx / width));
                                card.volLocal = f;
                                if (card.player)
                                    card.player.volume = f;
                            }

                            onPressed: mouse => {
                                volRelease.stop();
                                card.volDragging = true;
                                setFrac(mouse.x);
                            }
                            onPositionChanged: mouse => {
                                if (pressed && card.volDragging)
                                    setFrac(mouse.x);
                            }
                            onReleased: volRelease.restart()
                            onCanceled: card.volDragging = false
                        }
                    }
                }

                Column {
                    id: info
                    readonly property int align: {
                        if (root.textAlign === "center" || (root.textAlign === "auto" && root.full.info.center))
                            return Text.AlignHCenter;
                        return root.textAlign === "right" ? Text.AlignRight : Text.AlignLeft;
                    }
                    x: card.px("info")
                    y: card.py("info")
                    width: card.at("info", "w")
                    scale: card.ps("info")
                    spacing: 2
                    opacity: card.trackOpacity
                    transform: Translate {
                        x: card.trackShift
                    }

                    Item {
                        id: titleBox
                        readonly property bool rolls: root.marquee && titleText.implicitWidth > width + 1 && !card.idle
                        property real roll: 0
                        visible: root.showTitle || card.shownT < 1
                        width: parent.width
                        height: titleText.implicitHeight
                        clip: rolls
                        Text {
                            id: titleText
                            x: titleBox.rolls ? -titleBox.roll * (implicitWidth - titleBox.width) : 0
                            width: titleBox.rolls ? implicitWidth : titleBox.width
                            textFormat: Text.PlainText
                            text: card.shownTitle || (card.sample ? "Track title" : root.unknownTrackText)
                            color: root.tint(root.cText, root.aTitle)
                            font.family: root.fontFamily || Qt.application.font.family
                            font.pixelSize: Math.round(root.titleSize * card.at("info", "k"))
                            font.bold: true
                            elide: Text.ElideRight
                            horizontalAlignment: info.align
                        }
                        SequentialAnimation on roll {
                            running: titleBox.rolls && card.playing
                            loops: Animation.Infinite
                            PauseAnimation {
                                duration: 1800
                            }
                            NumberAnimation {
                                from: 0
                                to: 1
                                duration: Math.max(600, (titleText.implicitWidth - titleBox.width) * 28)
                            }
                            PauseAnimation {
                                duration: 1400
                            }
                            NumberAnimation {
                                to: 0
                                duration: 700
                                easing.type: Easing.InOutCubic
                            }
                        }
                    }
                    Text {
                        width: parent.width
                        opacity: card.contentFade
                        height: implicitHeight * card.contentFade
                        visible: root.showArtist
                        horizontalAlignment: info.align
                        textFormat: Text.PlainText
                        text: card.shownArtist || (card.sample ? "Artist" : "")
                        color: root.tint(root.cText, root.aArtist)
                        font.family: root.fontFamily || Qt.application.font.family
                        font.pixelSize: root.artistSize
                        elide: Text.ElideRight
                    }
                }

                Item {
                    id: progress
                    visible: root.showProgress && opacity > 0
                    opacity: root.full.ring ? 1 - card.contentFade : 1
                    x: card.px("progress")
                    y: card.py("progress")
                    width: card.at("progress", "w")
                    scale: card.ps("progress")
                    height: 14

                    Loader {
                        anchors.fill: parent
                        active: root.progressStyle === "wave"
                        sourceComponent: Item {
                            id: wave
                            // length of one wave, it runs only while the music plays
                            readonly property real len: 22
                            property real amp: card.playing ? 3.5 : 0
                            Behavior on amp {
                                NumberAnimation {
                                    duration: 400
                                }
                            }
                            property real phase: 0
                            NumberAnimation on phase {
                                from: 0
                                to: 1
                                duration: 1100
                                loops: Animation.Infinite
                                running: card.playing && wave.visible
                            }
                            Item {
                                width: Math.max(0, fill.width)
                                height: parent.height
                                clip: true
                                Shape {
                                    x: -wave.phase * wave.len
                                    height: parent.height
                                    preferredRendererType: Shape.CurveRenderer
                                    ShapePath {
                                        fillColor: "transparent"
                                        strokeWidth: root.progressHeight
                                        strokeColor: root.tint(card.accent, root.aProgress)
                                        capStyle: ShapePath.RoundCap
                                        joinStyle: ShapePath.RoundJoin
                                        PathPolyline {
                                            path: {
                                                const l = [];
                                                for (let x = 0; x <= track.width + wave.len; x += 2)
                                                    l.push(Qt.point(x, 7 + Math.sin(x / wave.len * 2 * Math.PI) * wave.amp));
                                                return l;
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Loader {
                        anchors.fill: parent
                        active: root.progressStyle === "segments"
                        sourceComponent: Row {
                            id: segs
                            readonly property int n: Math.max(2, root.progressSegments)
                            spacing: 2
                            Repeater {
                                model: segs.n
                                Rectangle {
                                    required property int index
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Math.max(1, (track.width - 2 * (segs.n - 1)) / segs.n)
                                    height: root.progressHeight * 2
                                    radius: Math.min(width, height) / 3
                                    color: root.tint(card.accent, fill.width > index / segs.n * track.width + 0.5 ? root.aProgress : root.aProgressTrack)
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: track
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: (progressMouse.containsMouse || card.seeking) ? root.progressHeight * 1.8 : root.progressHeight
                        radius: height / 2
                        color: root.progressStyle === "segments" ? "transparent" : root.tint(card.accent, root.aProgressTrack)
                        Behavior on height {
                            NumberAnimation {
                                duration: root.buttonAnimMs
                                easing.type: Easing.OutCubic
                            }
                        }

                        Rectangle {
                            id: fill
                            height: parent.height
                            radius: height / 2
                            opacity: root.progressStyle === "line" ? 1 : 0
                            color: root.tint(card.accent, root.aProgress)
                            width: {
                                if (card.seeking)
                                    return parent.width * card.seekFrac;
                                if (!card.player || card.player.length <= 0)
                                    return card.sample ? parent.width * 0.4 : 0;
                                // one step ahead, the animation needs that time to get there
                                const ahead = card.player.isPlaying && root.progressAnimMs > 0 ? root.progressAnimMs / 1000 : 0;
                                return parent.width * Math.min(1, (card.player.position + ahead) / card.player.length);
                            }
                            Behavior on width {
                                enabled: root.progressAnimMs > 0 && !changeAnim.running && !card.seeking
                                NumberAnimation {
                                    duration: root.progressAnimMs
                                    easing.type: Easing.Linear
                                }
                            }
                        }

                        Rectangle {
                            width: root.seekKnobSize
                            height: width
                            radius: width / 2
                            color: root.tint(card.accent, 1)
                            anchors.verticalCenter: parent.verticalCenter
                            x: Math.max(0, Math.min(parent.width, fill.width)) - width / 2
                            opacity: (progressMouse.containsMouse || card.seeking) ? 1 : 0
                            scale: card.seeking ? 1.3 : ((progressMouse.containsMouse) ? 1 : 0.6)
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: root.buttonAnimMs
                                }
                            }
                            Behavior on scale {
                                NumberAnimation {
                                    duration: root.buttonAnimMs
                                    easing.type: Easing.OutBack
                                }
                            }
                        }
                    }

                    Timer {
                        id: seekRelease
                        interval: 300
                        onTriggered: card.seeking = false
                    }

                    MouseArea {
                        id: progressMouse
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.topMargin: -9
                        anchors.bottomMargin: -9
                        hoverEnabled: true
                        preventStealing: true
                        cursorShape: Qt.PointingHandCursor

                        function frac(mx) {
                            return Math.max(0, Math.min(1, mx / width));
                        }

                        onPressed: mouse => {
                            if (!card.player || !card.player.canSeek || card.player.length <= 0)
                                return;
                            seekRelease.stop();
                            card.seeking = true;
                            card.seekFrac = frac(mouse.x);
                        }
                        onPositionChanged: mouse => {
                            if (pressed && card.seeking)
                                card.seekFrac = frac(mouse.x);
                        }
                        onReleased: mouse => {
                            if (!card.seeking)
                                return;
                            card.seekFrac = frac(mouse.x);
                            const p = card.player;
                            if (p && p.canSeek && p.length > 0) {
                                p.position = card.seekFrac * p.length;
                                p.positionChanged();
                            }
                            seekRelease.restart();
                        }
                        onCanceled: card.seeking = false
                    }
                }

                Item {
                    visible: root.showTime && opacity > 0
                    opacity: card.contentFade
                    x: card.px("time")
                    y: card.py("time")
                    width: card.at("time", "w")
                    scale: card.ps("time")
                    height: 14
                    Text {
                        anchors.left: parent.left
                        text: card.player ? root.fmt(card.seeking ? card.seekFrac * card.player.length : card.player.position) : card.sample ? "1:23" : ""
                        color: root.tint(root.cText, root.aTime)
                        font.family: root.fontFamily || Qt.application.font.family
                        font.pixelSize: root.timeSize
                    }
                    Text {
                        anchors.right: parent.right
                        text: card.player ? root.fmt(card.player.length) : card.sample ? "3:27" : ""
                        color: root.tint(root.cText, root.aTime)
                        font.family: root.fontFamily || Qt.application.font.family
                        font.pixelSize: root.timeSize
                    }
                }

                Row {
                    id: buttons
                    readonly property real k: root.full.buttons.k
                    visible: root.showButtons
                    x: card.px("buttons") - card.at("buttons", "al") * width
                    y: card.at("buttons", "cy") + root.part("buttonsY", 0) * card.shownT - height / 2
                    scale: card.ps("buttons")
                    spacing: Math.max(0, (root.small.cover.w - prevBtn.width - playBtn.width - nextBtn.width) / 2) * (1 - card.shownT) + root.buttonSpacing * k * card.shownT

                    Text {
                        id: shuffleBtn
                        readonly property bool on: card.player !== null && card.player.shuffleSupported && card.player.shuffle
                        visible: root.showExtra && card.shownT > 0.6 && (card.sample || (card.player !== null && card.player.shuffleSupported))
                        text: "󰒝"
                        color: root.tint(on ? card.accent : root.cIcon, on ? 1 : root.aIcon * 0.6)
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: root.iconSize * buttons.k * 0.72
                        anchors.verticalCenter: parent.verticalCenter
                        scale: shuffleBtnMouse.pressed ? root.pressScale : (shuffleBtnMouse.containsMouse ? root.hoverScale : 1)
                        Behavior on scale {
                            NumberAnimation {
                                duration: root.buttonAnimMs
                                easing.type: Easing.OutBack
                            }
                        }
                        MouseArea {
                            id: shuffleBtnMouse
                            anchors.fill: parent
                            anchors.margins: -6
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (card.player && card.player.canControl)
                                card.player.shuffle = !card.player.shuffle
                        }
                    }
                    Text {
                        id: prevBtn
                        property real nudge: 0
                        text: "⏮"
                        color: root.tint(root.cIcon, root.aIcon)
                        font.pixelSize: root.compactIconSize + (root.iconSize * buttons.k - root.compactIconSize) * card.shownT
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: (card.player && card.player.canGoPrevious) ? 1 : 0.35
                        scale: prevMouse.pressed ? root.pressScale : (prevMouse.containsMouse ? root.hoverScale : 1)
                        Behavior on scale {
                            NumberAnimation {
                                duration: root.buttonAnimMs
                                easing.type: Easing.OutBack
                            }
                        }
                        transform: Translate {
                            x: prevBtn.nudge
                        }
                        SequentialAnimation {
                            id: prevNudgeAnim
                            NumberAnimation {
                                target: prevBtn
                                property: "nudge"
                                to: -14
                                duration: root.buttonAnimMs * 0.4
                                easing.type: Easing.OutQuad
                            }
                            NumberAnimation {
                                target: prevBtn
                                property: "nudge"
                                to: 0
                                duration: root.buttonAnimMs * 1.4
                                easing.type: Easing.OutBack
                            }
                        }
                        MouseArea {
                            id: prevMouse
                            anchors.fill: parent
                            anchors.margins: -8
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (card.player && card.player.canGoPrevious) {
                                card.slideDir = -1;
                                prevNudgeAnim.restart();
                                card.skip(false);
                            }
                        }
                    }
                    Rectangle {
                        id: playBtn
                        width: root.compactPlayButtonSize + (root.playButtonSize * buttons.k - root.compactPlayButtonSize) * card.shownT
                        height: width
                        radius: width / 2
                        color: root.tint(root.cButton, root.aButton)
                        border.color: root.tint(root.cButton, root.aButtonBorder)
                        scale: playMouse.pressed ? root.pressScale : (playMouse.containsMouse ? root.hoverScale : 1)
                        Behavior on scale {
                            NumberAnimation {
                                duration: root.buttonAnimMs
                                easing.type: Easing.OutBack
                            }
                        }
                        Text {
                            id: playIcon
                            anchors.centerIn: parent
                            text: (card.player && card.player.isPlaying) ? "⏸" : "▶"
                            color: root.tint(root.cIcon, root.aIcon)
                            font.pixelSize: root.compactPlayIconSize + (root.playIconSize * buttons.k - root.compactPlayIconSize) * card.shownT
                        }
                        MouseArea {
                            id: playMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (card.player && card.player.canTogglePlaying) {
                                keepPausedTimer.stop();
                                card.player.togglePlaying();
                            }
                        }
                    }
                    Text {
                        id: nextBtn
                        property real nudge: 0
                        text: "⏭"
                        color: root.tint(root.cIcon, root.aIcon)
                        font.pixelSize: root.compactIconSize + (root.iconSize * buttons.k - root.compactIconSize) * card.shownT
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: (card.player && card.player.canGoNext) ? 1 : 0.35
                        scale: nextMouse.pressed ? root.pressScale : (nextMouse.containsMouse ? root.hoverScale : 1)
                        Behavior on scale {
                            NumberAnimation {
                                duration: root.buttonAnimMs
                                easing.type: Easing.OutBack
                            }
                        }
                        transform: Translate {
                            x: nextBtn.nudge
                        }
                        SequentialAnimation {
                            id: nextNudgeAnim
                            NumberAnimation {
                                target: nextBtn
                                property: "nudge"
                                to: 14
                                duration: root.buttonAnimMs * 0.4
                                easing.type: Easing.OutQuad
                            }
                            NumberAnimation {
                                target: nextBtn
                                property: "nudge"
                                to: 0
                                duration: root.buttonAnimMs * 1.4
                                easing.type: Easing.OutBack
                            }
                        }
                        MouseArea {
                            id: nextMouse
                            anchors.fill: parent
                            anchors.margins: -8
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (card.player && card.player.canGoNext) {
                                card.slideDir = 1;
                                nextNudgeAnim.restart();
                                card.skip(true);
                            }
                        }
                    }
                    Text {
                        id: loopBtn
                        readonly property bool on: card.player !== null && card.player.loopSupported && card.player.loopState !== MprisLoopState.None
                        visible: root.showExtra && card.shownT > 0.6 && (card.sample || (card.player !== null && card.player.loopSupported))
                        text: card.player !== null && card.player.loopSupported && card.player.loopState === MprisLoopState.Track ? "󰑘" : "󰑖"
                        color: root.tint(on ? card.accent : root.cIcon, on ? 1 : root.aIcon * 0.6)
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: root.iconSize * buttons.k * 0.72
                        anchors.verticalCenter: parent.verticalCenter
                        scale: loopBtnMouse.pressed ? root.pressScale : (loopBtnMouse.containsMouse ? root.hoverScale : 1)
                        Behavior on scale {
                            NumberAnimation {
                                duration: root.buttonAnimMs
                                easing.type: Easing.OutBack
                            }
                        }
                        MouseArea {
                            id: loopBtnMouse
                            anchors.fill: parent
                            anchors.margins: -6
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!card.player || !card.player.canControl)
                                    return;
                                const next = {
                                    [MprisLoopState.None]: MprisLoopState.Playlist,
                                    [MprisLoopState.Playlist]: MprisLoopState.Track,
                                    [MprisLoopState.Track]: MprisLoopState.None
                                };
                                card.player.loopState = next[card.player.loopState];
                            }
                        }
                    }
                }
            }

            Item {
                id: idleContent
                anchors.fill: parent
                opacity: card.idle ? 1 : 0
                visible: opacity > 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: root.fadeMs
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 12

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        opacity: card.contentFade
                        height: implicitHeight * card.contentFade
                        visible: root.playerH >= 120
                        text: root.idleIcon
                        color: root.tint(root.cText, 0.5)
                        font.family: root.fontFamily || Qt.application.font.family
                        font.pixelSize: Math.min(root.idleIconSize, root.playerH * 0.4)

                        SequentialAnimation on scale {
                            running: root.idlePulse && idleContent.visible
                            loops: Animation.Infinite
                            NumberAnimation {
                                to: 1.12
                                duration: 1400
                                easing.type: Easing.InOutSine
                            }
                            NumberAnimation {
                                to: 1.0
                                duration: 1400
                                easing.type: Easing.InOutSine
                            }
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.idleText
                        color: root.tint(root.cText, root.aArtist)
                        font.family: root.fontFamily || Qt.application.font.family
                        font.pixelSize: root.idleTextSize
                    }
                }
            }
        }
    }
}
