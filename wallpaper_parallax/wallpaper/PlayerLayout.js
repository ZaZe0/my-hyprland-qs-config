.pragma library

// where things are in every style. all of it is counted from the size of the card, so any style can be stretched
// ZaZe0_NotO
function infoH(o, k) { return (o.title ? o.th * k : 0) + (o.title && o.artist ? 2 : 0) + (o.artist ? o.ah : 0); }

function layout(style, w, h, o) {
    const tm = o.time ? 14 : 0, m = o.m;
    const out = (body, cover, info, progress, time, buttons, volume, more) => Object.assign({
        body: body || { x: 0, y: 0, w: w, h: h, r: Math.min(o.r, h / 2) }, cover: cover, info: info, progress: progress, time: time, buttons: buttons, volume: volume,
        hide: { x: w - 8 - o.hide, y: 8 }, background: true, ring: false
    }, more || {});

    if (style === "row") {
        const p = Math.min(m, h * 0.12), s = o.cover ? Math.min(h - 2 * p, w * 0.45) : 0, x = s ? p * 2 + s : p, tw = w - x - p, k = 0.72;
        const ih = infoH(o, 1), py = p + ih + 4;
        return out(null, { x: p, y: (h - s) / 2, w: s, h: s, r: o.cr }, { x: x, y: p, w: tw - o.hide, k: 1 }, { x: x, y: py, w: tw }, { x: x, y: py + 13, w: tw },
            { x: x + tw / 2, cy: h - p - o.play * k / 2, al: 0.5, k: k }, { x: p + 6, y: (h + s) / 2 - o.vh - 6, w: Math.max(90, s - 12) });
    }
    if (style === "bar") {
        const p = Math.min(10, h * 0.14), s = o.cover ? h - 2 * p : 0, x = s ? p * 2 + s : p * 2, k = Math.min(0.62, h * 0.6 / o.play);
        const ih = infoH(o, 1);
        return out(null, { x: p, y: p, w: s, h: s, r: Math.min(o.cr, s * 0.25) }, { x: x, y: (h - ih) / 2 - 3, w: w * 0.42 - x, k: 1 }, { x: x, y: h - 14, w: w - x - p * 2 },
            { x: w * 0.86 - p, y: h / 2 - 10, w: w * 0.14 }, { x: w * 0.53, cy: h / 2 - 3, al: 0.5, k: k }, { x: w * 0.65, y: h / 2 - o.vh / 2 - 3, w: w * 0.19 });
    }
    if (style === "poster") {
        const k = 0.85, cy = h - m * 0.7 - o.play * k / 2, ty = cy - o.play * k / 2 - 4 - tm, py = ty - 14, tw = w - 2 * m;
        return out(null, { x: 0, y: 0, w: o.cover ? w : 0, h: o.cover ? h : 0, r: o.r }, { x: m, y: py - 4 - infoH(o, 1.15), w: tw, k: 1.15 }, { x: m, y: py, w: tw }, { x: m, y: ty, w: tw },
            { x: w / 2, cy: cy, al: 0.5, k: k }, { x: 12, y: 12, w: w - 32 - o.hide });
    }
    if (style === "vinyl") {
        const p = Math.min(m, w * 0.07), k = 0.85, s = Math.min((w - 2 * p) / 1.42, h - 2 * p - infoH(o, 1) - 42 - tm - o.play * k);
        const iy = p + s + 12, py = iy + infoH(o, 1) + 6, tw = w - 2 * p;
        return out(null, { x: p, y: p, w: s, h: s, r: Math.min(o.cr, 10) }, { x: p, y: iy, w: tw, k: 1 }, { x: p, y: py, w: tw }, { x: p, y: py + 14, w: tw },
            { x: w / 2, cy: h - p * 0.8 - o.play * k / 2, al: 0.5, k: k }, { x: p + o.vm, y: p + s - o.vm - o.vh, w: s - 2 * o.vm });
    }
    if (style === "circle") {
        const d = Math.min(w, h), x = (w - d) / 2, y = (h - d) / 2, c = w / 2;
        return out({ x: x, y: y, w: d, h: d, r: d / 2 }, { x: x + 12, y: y + 12, w: o.cover ? d - 24 : 0, h: o.cover ? d - 24 : 0, r: d / 2 }, { x: c - d * 0.33, y: y + d * 0.36 - infoH(o, 1) / 2 - 8, w: d * 0.66, k: 1, center: true },
            { x: c - d * 0.3, y: y + d * 0.7, w: d * 0.6 }, { x: c - d * 0.23, y: y + d * 0.72, w: d * 0.46 }, { x: c, cy: y + d * 0.57, al: 0.5, k: 0.9 },
            { x: c - d * 0.24, y: y + d * 0.79, w: d * 0.48 }, { ring: true, hide: { x: c - o.hide / 2, y: y + 18 } });
    }
    // for those who remember the pencil
    if (style === "cassette") {
        const x = w * 0.07, tw = w * 0.86, lh = Math.max(40, infoH(o, 1) + 12), y = h * 0.07, s = o.cover ? lh - 10 : 0, k = Math.min(0.62, h * 0.16 / o.play), cy = h - h * 0.07 - o.play * k / 2;
        const top = y + lh + h * 0.04, bottom = cy - o.play * k / 2 - 16;
        return out(null, { x: x + 5, y: y + 5, w: s, h: s, r: 5 }, { x: x + s + 14, y: y + (lh - infoH(o, 1)) / 2, w: tw - s - 24 - o.hide, k: 1 }, { x: x, y: bottom, w: tw },
            { x: x, y: cy - 7, w: tw }, { x: w / 2, cy: cy, al: 0.5, k: k }, { x: w * 0.25, y: (top + bottom - o.vh) / 2, w: w * 0.5 },
            { label: { x: x, y: y, w: tw, h: lh }, window: { x: w * 0.14, y: top, w: w * 0.72, h: bottom - top - 4 } });
    }
    if (style === "minimal") {
        const k = 1.7, ih = infoH(o, k), b = 0.7;
        return out(null, { x: 0, y: 0, w: 0, h: 0, r: 0 }, { x: 0, y: 0, w: w, k: k }, { x: 0, y: ih + 4, w: w }, { x: 0, y: ih + 18, w: w },
            { x: 0, cy: h - o.play * b / 2, al: 0, k: b }, { x: w * 0.6, y: h - o.play * b / 2 - o.vh / 2, w: w * 0.4 }, { background: false });
    }
    const cw = w - 2 * m, room = h - o.bottom - o.play - tm - 28 - infoH(o, 1) - 14 - m;
    const ch = o.cover ? Math.max(0, Math.min(cw, room)) : 0, iy = m + ch + (o.cover ? 14 : m), py = iy + infoH(o, 1) + 14;
    return out(null, { x: o.cover ? (w - ch) / 2 : m, y: m, w: o.cover ? ch : cw, h: ch, r: o.cr }, { x: m, y: iy, w: cw, k: 1 }, { x: m, y: py, w: cw }, { x: m, y: py + 14, w: cw },
        { x: w / 2, cy: h - o.bottom - o.play / 2, al: 0.5, k: 1 }, { x: m + o.vm, y: Math.max(4, m + ch - o.vm - o.vh), w: cw - 2 * o.vm });
}

function compact(w, h, o) {
    const m = o.m, cw = w - 2 * m, y = m / 2, py = y + o.th + 10;
    return { body: { x: 0, y: 0, w: w, h: h, r: Math.min(o.r, h / 2) }, cover: { x: m, y: y, w: cw, h: 0, r: o.cr }, info: { x: m, y: y, w: cw - o.hide - 6, k: 1 }, progress: { x: m, y: py, w: cw },
        time: { x: m, y: py + 14, w: cw }, buttons: { x: w / 2, cy: h - o.smallBottom - o.smallPlay / 2, al: 0.5, k: 1 }, volume: { x: m, y: y, w: cw }, hide: { x: w - 8 - o.hide, y: 8 } };
}
