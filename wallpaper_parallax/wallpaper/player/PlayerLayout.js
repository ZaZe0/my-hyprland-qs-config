.pragma library

// where things are in every style. all of it is counted from the size of the card, so any style can be stretched
// ZaZe0_NotO

// o comes from Player.qml: what is shown and how big it is
//   th, ah = height of the title and the artist, play = play button, vh, vm = volume height and margin, m = card margin

function infoH(o, k) {
    const gap = o.title && o.artist ? 2 : 0;
    return (o.title ? o.th * k : 0) + gap + (o.artist ? o.ah : 0);
}

function timeH(o) {
    return o.time ? 14 : 0;
}

function row(w, h, o) {
    const pad = Math.min(o.m, h * 0.12);
    const cover = o.cover ? Math.min(h - 2 * pad, w * 0.45) : 0;
    const x = cover ? pad * 2 + cover : pad;
    const textW = w - x - pad;
    const barY = pad + infoH(o, 1) + 4;
    const k = 0.72;
    return {
        cover: { x: pad, y: (h - cover) / 2, w: cover, h: cover, r: o.cr },
        info: { x: x, y: pad, w: textW - o.hide, k: 1 },
        progress: { x: x, y: barY, w: textW },
        time: { x: x, y: barY + 13, w: textW },
        buttons: { x: x + textW / 2, cy: h - pad - o.play * k / 2, al: 0.5, k: k },
        volume: { x: pad + 6, y: (h + cover) / 2 - o.vh - 6, w: Math.max(90, cover - 12) }
    };
}

function bar(w, h, o) {
    const pad = Math.min(10, h * 0.14);
    const cover = o.cover ? h - 2 * pad : 0;
    const x = cover ? pad * 2 + cover : pad * 2;
    const k = Math.min(0.62, h * 0.6 / o.play);
    return {
        cover: { x: pad, y: pad, w: cover, h: cover, r: Math.min(o.cr, cover * 0.25) },
        info: { x: x, y: (h - infoH(o, 1)) / 2 - 3, w: w * 0.42 - x, k: 1 },
        progress: { x: x, y: h - 14, w: w - x - pad * 2 },
        time: { x: w * 0.86 - pad, y: h / 2 - 10, w: w * 0.14 },
        buttons: { x: w * 0.53, cy: h / 2 - 3, al: 0.5, k: k },
        volume: { x: w * 0.65, y: h / 2 - o.vh / 2 - 3, w: w * 0.19 }
    };
}

// counted from the bottom up
function poster(w, h, o) {
    const m = o.m;
    const k = 0.85;
    const textW = w - 2 * m;
    const buttonsY = h - m * 0.7 - o.play * k / 2;
    const timeY = buttonsY - o.play * k / 2 - 4 - timeH(o);
    const barY = timeY - 14;
    return {
        cover: { x: 0, y: 0, w: o.cover ? w : 0, h: o.cover ? h : 0, r: o.r },
        info: { x: m, y: barY - 4 - infoH(o, 1.15), w: textW, k: 1.15 },
        progress: { x: m, y: barY, w: textW },
        time: { x: m, y: timeY, w: textW },
        buttons: { x: w / 2, cy: buttonsY, al: 0.5, k: k },
        volume: { x: 12, y: 12, w: w - 32 - o.hide }
    };
}

function vinyl(w, h, o) {
    const pad = Math.min(o.m, w * 0.07);
    const k = 0.85;
    const textW = w - 2 * pad;
    // the record sticks out, so the sleeve can't take the whole width
    const sleeve = Math.min(textW / 1.42, h - 2 * pad - infoH(o, 1) - 42 - timeH(o) - o.play * k);
    const infoY = pad + sleeve + 12;
    const barY = infoY + infoH(o, 1) + 6;
    return {
        cover: { x: pad, y: pad, w: sleeve, h: sleeve, r: Math.min(o.cr, 10) },
        info: { x: pad, y: infoY, w: textW, k: 1 },
        progress: { x: pad, y: barY, w: textW },
        time: { x: pad, y: barY + 14, w: textW },
        buttons: { x: w / 2, cy: h - pad * 0.8 - o.play * k / 2, al: 0.5, k: k },
        volume: { x: pad + o.vm, y: pad + sleeve - o.vm - o.vh, w: sleeve - 2 * o.vm }
    };
}

function circle(w, h, o) {
    const d = Math.min(w, h);
    const x = (w - d) / 2;
    const y = (h - d) / 2;
    const mid = w / 2;
    const cover = o.cover ? d - 24 : 0;
    return {
        ring: true,
        body: { x: x, y: y, w: d, h: d, r: d / 2 },
        cover: { x: x + 12, y: y + 12, w: cover, h: cover, r: d / 2 },
        info: { x: mid - d * 0.33, y: y + d * 0.36 - infoH(o, 1) / 2 - 8, w: d * 0.66, k: 1, center: true },
        progress: { x: mid - d * 0.3, y: y + d * 0.7, w: d * 0.6 },
        time: { x: mid - d * 0.23, y: y + d * 0.72, w: d * 0.46 },
        buttons: { x: mid, cy: y + d * 0.57, al: 0.5, k: 0.9 },
        volume: { x: mid - d * 0.24, y: y + d * 0.79, w: d * 0.48 },
        hide: { x: mid - o.hide / 2, y: y + 18 }
    };
}

// for those who remember the pencil
function cassette(w, h, o) {
    const x = w * 0.07;
    const y = h * 0.07;
    const labelW = w * 0.86;
    const labelH = Math.max(40, infoH(o, 1) + 12);
    const cover = o.cover ? labelH - 10 : 0;
    const k = Math.min(0.62, h * 0.16 / o.play);
    const buttonsY = h - h * 0.07 - o.play * k / 2;
    const top = y + labelH + h * 0.04;
    const bottom = buttonsY - o.play * k / 2 - 16;
    return {
        label: { x: x, y: y, w: labelW, h: labelH },
        window: { x: w * 0.14, y: top, w: w * 0.72, h: bottom - top - 4 },
        cover: { x: x + 5, y: y + 5, w: cover, h: cover, r: 5 },
        info: { x: x + cover + 14, y: y + (labelH - infoH(o, 1)) / 2, w: labelW - cover - 24 - o.hide, k: 1 },
        progress: { x: x, y: bottom, w: labelW },
        time: { x: x, y: buttonsY - 7, w: labelW },
        buttons: { x: w / 2, cy: buttonsY, al: 0.5, k: k },
        volume: { x: w * 0.25, y: (top + bottom - o.vh) / 2, w: w * 0.5 }
    };
}

function minimal(w, h, o) {
    const k = 1.7;
    const textH = infoH(o, k);
    const buttonsY = h - o.play * 0.7 / 2;
    return {
        background: false,
        cover: { x: 0, y: 0, w: 0, h: 0, r: 0 },
        info: { x: 0, y: 0, w: w, k: k },
        progress: { x: 0, y: textH + 4, w: w },
        time: { x: 0, y: textH + 18, w: w },
        buttons: { x: 0, cy: buttonsY, al: 0, k: 0.7 },
        volume: { x: w * 0.6, y: buttonsY - o.vh / 2, w: w * 0.4 }
    };
}

function card(w, h, o) {
    const m = o.m;
    const innerW = w - 2 * m;
    const room = h - o.bottom - o.play - timeH(o) - 28 - infoH(o, 1) - 14 - m;
    const cover = o.cover ? Math.max(0, Math.min(innerW, room)) : 0;
    const infoY = m + cover + (o.cover ? 14 : m);
    const barY = infoY + infoH(o, 1) + 14;
    return {
        cover: { x: o.cover ? (w - cover) / 2 : m, y: m, w: o.cover ? cover : innerW, h: cover, r: o.cr },
        info: { x: m, y: infoY, w: innerW, k: 1 },
        progress: { x: m, y: barY, w: innerW },
        time: { x: m, y: barY + 14, w: innerW },
        buttons: { x: w / 2, cy: h - o.bottom - o.play / 2, al: 0.5, k: 1 },
        volume: { x: m + o.vm, y: Math.max(4, m + cover - o.vm - o.vh), w: innerW - 2 * o.vm }
    };
}

function layout(style, w, h, o) {
    const styles = { row, bar, poster, vinyl, circle, cassette, minimal };
    const common = {
        body: { x: 0, y: 0, w: w, h: h, r: Math.min(o.r, h / 2) },
        hide: { x: w - 8 - o.hide, y: 8 },
        background: true,
        ring: false
    };
    return Object.assign(common, (styles[style] || card)(w, h, o));
}

// the folded card
function compact(w, h, o) {
    const m = o.m;
    const innerW = w - 2 * m;
    const y = m / 2;
    const barY = y + o.th + 10;
    return {
        body: { x: 0, y: 0, w: w, h: h, r: Math.min(o.r, h / 2) },
        cover: { x: m, y: y, w: innerW, h: 0, r: o.cr },
        info: { x: m, y: y, w: innerW - o.hide - 6, k: 1 },
        progress: { x: m, y: barY, w: innerW },
        time: { x: m, y: barY + 14, w: innerW },
        buttons: { x: w / 2, cy: h - o.smallBottom - o.smallPlay / 2, al: 0.5, k: 1 },
        volume: { x: m, y: y, w: innerW },
        hide: { x: w - 8 - o.hide, y: 8 }
    };
}
