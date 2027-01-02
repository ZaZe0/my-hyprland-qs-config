.pragma library
.import "scan.js" as Scan

function isList(path) { return ["widgets.items", "copies", "parallax.layers"].indexOf(path.join(".")) >= 0; }
function tag(doc) {
    const t = l => Array.isArray(l) ? l.map((e, i) => Object.assign({ _src: i }, typeof e === "string" ? { file: e } : e)) : l;
    const o = Object.assign({}, doc);
    if (o.copies) o.copies = t(o.copies);
    if (o.widgets && o.widgets.items) o.widgets = Object.assign({}, o.widgets, { items: t(o.widgets.items) });
    if (o.parallax && o.parallax.layers) o.parallax = Object.assign({}, o.parallax, { layers: t(o.parallax.layers) });
    return o;
}
function clean(v) {
    if (Array.isArray(v)) return v.map(clean);
    if (!v || typeof v !== "object") return v;
    const o = {};
    for (const k in v) if (k !== "_src") o[k] = clean(v[k]);
    return o;
}
function plain(v) { return !!v && typeof v === "object" && !Array.isArray(v); }
function same(a, b) {
    if (a === b) return true;
    if (!a || !b || typeof a !== "object" || typeof b !== "object" || Array.isArray(a) !== Array.isArray(b)) return false;
    const x = Object.keys(a), y = Object.keys(b);
    return x.length === y.length && x.every(k => same(a[k], b[k]));
}

function find(text, path) {
    let n = Scan.parse(text);
    for (const k of path) {
        n = (n.kids || []).find(c => String(c.key) === String(k));
        if (!n) return null;
    }
    return n;
}
function padOf(text, at) { return /^[ \t]*/.exec(text.slice(text.lastIndexOf("\n", at - 1) + 1))[0]; }
function oneLine(v) {
    if (Array.isArray(v)) return "[" + v.map(oneLine).join(", ") + "]";
    if (!plain(v)) return JSON.stringify(v);
    const k = Object.keys(v);
    return k.length ? "{ " + k.map(x => JSON.stringify(x) + ": " + oneLine(v[x])).join(", ") + " }" : "{}";
}
function pretty(v, pad, top) {
    const line = oneLine(v);
    if (!plain(v) && !(Array.isArray(v) && v.some(plain))) return line;
    if (!top && line.length < 90) return line;
    if (Array.isArray(v)) return "[\n" + v.map(x => pad + "  " + pretty(x, pad + "  ", true)).join(",\n") + "\n" + pad + "]";
    const rows = [];
    for (const k in v) {
        const t = JSON.stringify(k) + ": " + pretty(v[k], pad + "  ");
        if (k === "y" && rows.length && /^"x"/.test(rows[rows.length - 1])) rows[rows.length - 1] += ", " + t;
        else rows.push(t);
    }
    return "{\n" + rows.map(x => pad + "  " + x).join(",\n") + "\n" + pad + "}";
}

function add(text, path, obj) {
    const n = find(text, path), show = pad => path[0] === "parallax" ? oneLine(obj) : pretty(obj, pad, true);
    const pad0 = padOf(text, n.start), last = n.kids[n.kids.length - 1];
    if (!last) {
        const body = text.slice(0, n.end - 1).replace(/\s+$/, "");
        return body + "\n" + pad0 + "  " + show(pad0 + "  ") + "\n" + pad0 + "]" + text.slice(n.end);
    }
    const pad = text.slice(text.lastIndexOf("\n", last.start) + 1, last.start).trim() ? pad0 + "  " : padOf(text, last.start);
    const tail = text.slice(last.end, n.end - 1), nl = tail.indexOf("\n");
    const line = nl < 0 ? tail.replace(/\s+$/, "") : tail.slice(0, nl);
    const comma = /^\s*,/.test(tail) ? "" : ",";
    return text.slice(0, last.end) + comma + line + "\n" + pad + show(pad)
        + (nl < 0 ? "\n" + pad0 : tail.slice(nl)) + text.slice(n.end - 1);
}
function cut(text, start, stop) {
    const from = text.lastIndexOf("\n", start) + 1, own = !text.slice(from, start).trim();
    let end = stop + /^[ \t]*,?[ \t]*/.exec(text.slice(stop))[0].length;
    const note = /^\/\/[^\n]*/.exec(text.slice(end));
    if (note && own) end += note[0].length;
    const whole = own && (text[end] === "\n" || end >= text.length);
    return text.slice(0, whole ? from : start) + text.slice(whole ? end + 1 : end);
}
function remove(text, path, index) {
    const n = find(text, path.concat(index));
    return n ? cut(text, n.start, n.end) : text;
}
function permute(text, path, order) {
    // [value][comma][comment], the comma stays where it was, the rest moves
    const eol = at => { const e = text.indexOf("\n", at); return e < 0 ? text.length : e; };
    const kids = find(text, path).kids, alone = kids.every((k, i) => !i || text.slice(kids[i - 1].end, k.start).indexOf("\n") >= 0);
    const tails = kids.map(k => alone ? /^([ \t]*,)?([ \t]*\/\/[^\r\n]*)?/.exec(text.slice(k.end, eol(k.end))) : ["", "", ""]);
    const own = tails.every((t, i) => t[2] || /^[ \t]*,?[ \t]*\r?$/.test(text.slice(kids[i].end, eol(kids[i].end))));
    const parts = order.map(i => ({ value: text.slice(kids[i].start, kids[i].end), note: alone && own ? tails[i][2] || "" : "" }));
    for (let i = kids.length - 1; i >= 0; i--) {
        const comma = alone && own ? tails[i][1] || "" : "", stop = kids[i].end + (alone && own ? tails[i][0].length : 0);
        text = text.slice(0, kids[i].start) + parts[i].value + comma + parts[i].note + text.slice(stop);
    }
    return text;
}
function list(t, a, b, p) {
    b.forEach(e => {
        if (e._src === undefined || same(a[e._src], e)) return;
        const q = p.concat(e._src), n = find(t, q);
        if (n.obj) t = diff(t, a[e._src], e, q);
        else t = t.slice(0, n.start) + oneLine(clean(e)) + t.slice(n.end);
    });
    const now = a.map((x, i) => i);
    for (let i = a.length - 1; i >= 0; i--)
        if (!b.some(e => e._src === i)) { t = remove(t, p, i); now.splice(i, 1); }
    b.forEach((e, j) => { if (e._src === undefined) { t = add(t, p, clean(e)); now.push("new" + j); } });
    const order = b.map((e, j) => now.indexOf(e._src === undefined ? "new" + j : e._src));
    return order.every((x, i) => x === i) ? t : permute(t, p, order);
}

function put(text, path, val) {
    val = clean(val);
    const n = find(text, path);
    if (n) {
        if (plain(val)) return text.slice(0, n.start) + pretty(val, padOf(text, n.start)) + text.slice(n.end);
        return Scan.set(text, path, val);
    }
    const up = find(text, path.slice(0, -1)), key = JSON.stringify(path[path.length - 1]) + ": ";
    if (!up || !up.obj) throw new Error("can't add " + path.join("."));
    const last = up.kids[up.kids.length - 1];
    if (path.length === 1 && last) {
        const tail = text.slice(last.end), nl = tail.indexOf("\n"), line = nl < 0 ? "" : tail.slice(0, nl);
        const comma = /^\s*,/.test(tail) ? "" : ",", rest = nl < 0 ? "\n" + tail : tail.slice(nl);
        const head = path[0] === "copies" ? "  // copies made in deskedit. \"type\" is clock, player, lyrics or visualizer, the rest is the same as in the original\n" : "";
        return text.slice(0, last.end) + comma + line + "\n\n" + head + "  " + key + pretty(val, "  ", true) + rest;
    }
    if (last && text.slice(up.start, up.end).indexOf("\n") < 0)
        return text.slice(0, last.end) + ", " + key + oneLine(val) + text.slice(last.end);
    const pad = padOf(text, up.start) + "  ";
    const at = up.start + 1 + /^(?:[ \t]*\/\/[^\r\n]*)?/.exec(text.slice(up.start + 1))[0].length;
    return text.slice(0, at) + "\n" + pad + key + pretty(val, pad) + (last ? "," : "\n" + padOf(text, up.start)) + text.slice(at);
}
function drop(text, path) {
    const n = find(text, path);
    return n ? cut(text, text.lastIndexOf(JSON.stringify(n.key), n.start - 1), n.end) : text;
}

// writes only what changed, comments stay where they were
function diff(t, a, b, p) {
    for (const k in b) {
        if (k === "_src" || same(a[k], b[k])) continue;
        const q = p.concat(k);
        if (a[k] === undefined) t = put(t, q, b[k]);
        else if (plain(a[k]) && plain(b[k])) t = diff(t, a[k], b[k], q);
        else if (isList(q) && Array.isArray(a[k])) t = list(t, a[k], b[k], q);
        else t = put(t, q, b[k]);
    }
    for (const k in a) if (k !== "_src" && b[k] === undefined) t = drop(t, p.concat(k));
    return t;
}
