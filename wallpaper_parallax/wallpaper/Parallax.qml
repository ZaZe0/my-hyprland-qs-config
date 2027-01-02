import Quickshell
import QtQuick

// settings.json -> parallax
// ZaZe0_NotO
Item {
    id: root

    required property var cfg
    required property var win

    property real cx: 0
    property real cy: 0
    // the first one tells the lyrics when the sound stops
    property var visualizers: []
    readonly property var visualizer: visualizers.length ? visualizers[0] : null

    anchors.fill: parent
    clip: true

    readonly property var layers: Array.isArray(cfg.layers) ? cfg.layers : []
    readonly property real strength: num(cfg.strength, 20)
    readonly property bool invert: cfg.invert === true
    readonly property int smoothMs: num(cfg.smoothMs, 150)

    // how the layers follow the mouse
    readonly property string motion: cfg.motion !== undefined ? cfg.motion : "smooth"
    readonly property string axis: cfg.axis !== undefined ? cfg.axis : "both"
    readonly property real bounce: Math.max(0, Math.min(0.95, num(cfg.bounce, 0.6)))
    readonly property real lag: Math.max(1, num(cfg.lag, 4))
    readonly property real deadZone: Math.max(0, Math.min(0.95, num(cfg.deadZone, 0.35)))
    readonly property real drift: Math.max(0, Math.min(1, num(cfg.drift, 0.5)))
    readonly property real driftSec: Math.max(1, num(cfg.driftSec, 24))

    // which layer goes which way, works with any motion
    readonly property string spread: cfg.spread !== undefined ? cfg.spread : "normal"
    readonly property real pivot: Math.max(0.05, Math.min(0.95, num(cfg.pivot, 0.5)))
    readonly property real backForce: Math.max(0, Math.min(1, num(cfg.backForce, 1)))

    // the widget editor is open, stand in the center
    property bool still: false

    readonly property real rx: Math.max(-1, Math.min(1, ((cx - win.screen.x) / Math.max(1, win.screen.width)) * 2 - 1))
    readonly property real ry: Math.max(-1, Math.min(1, ((cy - win.screen.y) / Math.max(1, win.screen.height)) * 2 - 1))

    readonly property real tx: axis === "y" ? 0 : target(rx, pushX)
    readonly property real ty: axis === "x" ? 0 : target(ry, pushY)
    function target(r, push) {
        if (motion === "spring")
            return r * 0.8;
        if (motion === "push")
            return push;
        if (motion === "swirl")
            return r * 0.75;
        if (motion === "drift")
            return r * (1 - drift);
        if (motion === "edges")
            return Math.sign(r) * Math.pow(Math.max(0, Math.abs(r) - deadZone) / (1 - deadZone), 1.5);
        return r;
    }

    property real pushX: 0
    property real pushY: 0
    property real lastX: 0
    property real lastY: 0
    property real lastT: 0
    onMotionChanged: {
        lastX = rx;
        lastY = ry;
    }
    onRxChanged: if (motion === "push")
        Qt.callLater(kick)
    onRyChanged: if (motion === "push")
        Qt.callLater(kick)
    // push: speed of the cursor, and back to the center when it stops
    function kick() {
        const now = Date.now(), dt = Math.max(5, Math.min(50, now - lastT)) / 1000;
        const mix = (old, d) => old * 0.5 + 0.5 * Math.max(-1, Math.min(1, d / dt * 0.25));
        pushX = mix(pushX, rx - lastX);
        pushY = mix(pushY, ry - lastY);
        lastX = rx;
        lastY = ry;
        lastT = now;
        rest.restart();
    }
    Timer {
        id: rest
        interval: 120
        onTriggered: {
            root.pushX = 0;
            root.pushY = 0;
        }
    }

    property real nx: tx
    property real ny: ty
    Behavior on nx {
        enabled: root.motion !== "spring"
        NumberAnimation {
            duration: root.smoothMs
            easing.type: Easing.OutCubic
        }
    }
    Behavior on ny {
        enabled: root.motion !== "spring"
        NumberAnimation {
            duration: root.smoothMs
            easing.type: Easing.OutCubic
        }
    }

    component Spring: SpringAnimation {
        readonly property real w: Math.PI * 1000 / Math.max(60, root.smoothMs)
        spring: w * w * 0.016
        damping: 2 * (1 - root.bounce) * w * 0.016
        epsilon: 0.0005
    }
    property real sx: motion === "spring" ? tx : 0
    property real sy: motion === "spring" ? ty : 0
    Behavior on sx {
        enabled: root.motion === "spring"
        Spring {}
    }
    Behavior on sy {
        enabled: root.motion === "spring"
        Spring {}
    }

    // counted frame by frame, but only while something moves
    readonly property bool byFrame: motion === "snake" || motion === "swirl"
    property real clock: 0
    property var hist: []
    property real wx: 0
    property real wy: 0
    property real vx: 0
    property real vy: 0
    onTxChanged: wake()
    onTyChanged: wake()
    onByFrameChanged: wake()
    function wake() {
        if (!byFrame || sim.running)
            return;
        hist = [[clock - 1000, nx, ny], [clock, nx, ny]];
        sim.start();
    }
    FrameAnimation {
        id: sim
        onTriggered: root.step(Math.min(0.05, frameTime))
    }
    function step(dt) {
        if (!byFrame) {
            sim.stop();
            return;
        }
        if (motion === "swirl") {
            const w = Math.PI * 1000 / Math.max(60, smoothMs), h = dt / 8, drag = 1.2 * Math.max(0.2, 1 - bounce);
            let x = wx, y = wy;
            for (let i = 0; i < 8; i++) {
                // a spring plus a force to the side of the speed, and it swirls
                const ax = w * w * (tx - x) - drag * w * vx - 1.2 * w * vy;
                const ay = w * w * (ty - y) - drag * w * vy + 1.2 * w * vx;
                vx += ax * h;
                vy += ay * h;
                x += vx * h;
                y += vy * h;
            }
            const done = Math.abs(tx - x) + Math.abs(ty - y) < 0.005 && Math.abs(vx) + Math.abs(vy) < 0.03;
            if (done) {
                vx = 0;
                vy = 0;
                sim.stop();
            }
            wx = done ? tx : x;
            wy = done ? ty : y;
            return;
        }
        const now = clock + dt, max = smoothMs * lag / 2000;
        hist.push([now, nx, ny]);
        while (hist.length > 2 && hist[1][0] < now - max)
            hist.shift();
        clock = now;
        if (nx === tx && ny === ty && hist.every(p => p[1] === nx && p[2] === ny))
            sim.stop();
    }
    // where the cursor was when the wave left for this depth
    function past(depth, k) {
        const t = clock - (1 - depth) * smoothMs * lag / 2000;
        let i = hist.length - 1;
        if (i < 0)
            return k === 1 ? nx : ny;
        while (i > 0 && hist[i][0] > t)
            i--;
        const a = hist[i], b = hist[Math.min(hist.length - 1, i + 1)];
        return b[0] > a[0] ? a[k] + (b[k] - a[k]) * Math.max(0, Math.min(1, (t - a[0]) / (b[0] - a[0]))) : a[k];
    }

    // figure eight, closes without a jump
    property real phase: 0
    NumberAnimation on phase {
        id: driftAnim
        running: root.motion === "drift" && !root.still
        from: 0
        to: 2 * Math.PI
        duration: root.driftSec * 1000
        loops: Animation.Infinite
        onStopped: root.phase = 0
        onDurationChanged: if (running)
            restart()
    }

    // never past 1, the layer would run out of picture
    function pos(n, s, own) {
        const v = motion === "spring" ? s : motion === "drift" ? n + own * drift : n;
        return Math.max(-1, Math.min(1, v));
    }

    function num(v, d) {
        return (typeof v === "number" && isFinite(v)) ? v : d;
    }

    function url(p) {
        if (p === undefined || p === null || p === "")
            return "";
        p = String(p);
        if (p.indexOf("://") !== -1 || p.startsWith("qrc:"))
            return p;
        if (p.startsWith("~/"))
            p = Quickshell.env("HOME") + p.slice(1);
        if (!p.startsWith("/"))
            p = Quickshell.shellPath(p);
        return "file://" + p.split("/").map(encodeURIComponent).join("/");
    }

    function hasAt(c) {
        return !!c && c.atLayer !== undefined;
    }
    // "screens": ["DP-1"] works in any module. no list = everywhere
    property bool everywhere: false
    readonly property string screenName: win && win.screen ? win.screen.name : ""
    function isFor(c, name) {
        const l = c ? c.screens : undefined;
        return !Array.isArray(l) || !l.length || l.indexOf(name) >= 0;
    }
    function here(c) {
        return everywhere || isFor(c, screenName);
    }

    function placeOf(c) {
        return hasAt(c) ? num(c.atLayer, 0) : num(c ? c.afterLayer : undefined, 0);
    }
    function zOf(c) {
        return placeOf(c) + (hasAt(c) ? 0.25 : 0.5) + num(c ? c.zOffset : undefined, 0);
    }
    function depthOf(c) {
        if (!c || c.parallax === false || layers.length === 0)
            return -1;
        const follow = num(c.followLayer, placeOf(c) + (hasAt(c) ? 0 : 0.5));
        const lo = Math.max(0, Math.min(layers.length - 1, Math.floor(follow)));
        const hi = Math.min(layers.length - 1, lo + 1);
        if (!hasDepth(lo) && !hasDepth(hi))
            return Math.min(1, (follow + 1) / layers.length);
        const t = Math.max(0, Math.min(1, follow - lo));
        return layerDepth(lo) * (1 - t) + layerDepth(hi) * t;
    }
    // "depth" from parallax_generator, or just the order of layers
    function hasDepth(i) {
        return !!layers[i] && typeof layers[i].depth === "number";
    }
    function layerDepth(i) {
        return hasDepth(i) ? layers[i].depth : (i + 1) / layers.length;
    }
    // depth -> [a, b, c, d]:  x = a*mouseX + b*mouseY,  y = c*mouseX + d*mouseY
    function share(depth) {
        const same = k => [k, 0, 0, k], turn = (a, k) => [Math.cos(a) * k, -Math.sin(a) * k, Math.sin(a) * k, Math.cos(a) * k];
        if (spread === "normal")
            return same(depth);
        const far = layerDepth(0), near = layerDepth(layers.length - 1);
        const t = near > far ? Math.max(0, Math.min(1, (depth - far) / (near - far))) : 1;
        const back = (1 - t) * Math.PI;
        switch (spread) {
        case "opposite":
            return same(t >= pivot ? (t - pivot) / (1 - pivot) : (t / pivot - 1) * backForce);
        case "reverse":
            return same(1 - t * 0.9);
        case "fan":
            return turn(back, 1);
        case "side":
            return turn(back / 2, 1);
        case "spiral":
            return turn(back * 2, 0.35 + 0.65 * t);
        case "sandwich":
            return same(Math.cos(back * 2));
        case "alternate":
            return between(depth, (n, d) => same((n % 2 ? -1 : 1) * d));
        case "weave":
            return between(depth, (n, d) => n % 2 ? [0, 0, 0, d] : [d, 0, 0, 0]);
        }
        return same(depth);
    }
    // every other layer. things between two layers get the average
    function between(depth, fn) {
        const last = layers.length - 1, of = i => fn(last - i, Math.max(0.3, layerDepth(i)));
        let i = 0;
        while (i < last - 1 && layerDepth(i + 1) < depth)
            i++;
        const j = Math.min(last, i + 1), a = layerDepth(i), b = layerDepth(j), k = b > a ? Math.max(0, Math.min(1, (depth - a) / (b - a))) : 1;
        const p = of(i), q = of(j);
        return p.map((v, n) => v * (1 - k) + q[n] * k);
    }
    function px(depth) {
        if (motion === "snake")
            return past(depth, 1);
        if (motion === "swirl")
            return axis === "y" ? 0 : Math.max(-1, Math.min(1, wx));
        return pos(nx, sx, axis === "y" ? 0 : Math.sin(phase));
    }
    function py(depth) {
        if (motion === "snake")
            return past(depth, 2);
        if (motion === "swirl")
            return axis === "x" ? 0 : Math.max(-1, Math.min(1, wy));
        return pos(ny, sy, axis === "x" ? 0 : Math.sin(2 * phase) * 0.7);
    }
    function shift(v) {
        return (invert ? 1 : -1) * Math.max(-1, Math.min(1, v)) * strength;
    }
    // far layers are lazy, close ones run. unless spread says otherwise. below 0 = stand still
    function dx(depth) {
        if (depth < 0)
            return 0;
        const k = share(depth);
        return shift(px(depth) * k[0] + (k[1] && axis === "both" ? py(depth) * k[1] : 0));
    }
    function dy(depth) {
        if (depth < 0)
            return 0;
        const k = share(depth);
        return shift(py(depth) * k[3] + (k[2] && axis === "both" ? px(depth) * k[2] : 0));
    }

    Repeater {
        model: root.layers.length

        Item {
            id: lay

            required property int index
            readonly property var opts: {
                const l = root.layers[index];
                return (typeof l === "string") ? ({
                    file: l
                }) : (l || ({}));
            }
            readonly property real depth: root.layerDepth(index)
            readonly property real speed: root.num(opts.speed, 0)
            property real scroll: 0

            z: index
            width: root.width + 2 * root.strength
            height: root.height + 2 * root.strength
            x: -root.strength + root.num(opts.x, 0) + root.dx(depth)
            y: -root.strength + root.num(opts.y, 0) + root.dy(depth)
            scale: root.num(opts.scale, 1)
            opacity: root.num(opts.opacity, 1)

            NumberAnimation on scroll {
                id: scrollAnim
                running: lay.speed !== 0 && lay.width > 0
                from: lay.speed > 0 ? 0 : lay.width
                to: lay.speed > 0 ? lay.width : 0
                duration: Math.max(1, Math.abs(lay.width / (lay.speed || 1)) * 1000)
                loops: Animation.Infinite
            }
            onSpeedChanged: {
                scroll = 0;
                if (scrollAnim.running)
                    scrollAnim.restart();
            }
            onWidthChanged: if (scrollAnim.running)
                scrollAnim.restart()

            Repeater {
                model: lay.speed === 0 ? 1 : 2

                Image {
                    required property int index
                    x: lay.scroll - index * lay.width
                    width: lay.width
                    height: lay.height

                    source: root.url(lay.opts.file)
                    fillMode: lay.opts.crop ? Image.PreserveAspectCrop : Image.PreserveAspectFit
                    smooth: true
                    asynchronous: true
                    cache: true
                }
            }
        }
    }
}
