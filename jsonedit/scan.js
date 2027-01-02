.pragma library
function parse(s) {
    let i = 0, note = "", block = "";
    const clean = c => c.replace(/^[\/*\s─═]+|[\s─═*\/]+$/g, "");
    function skip() {
        let lines = 0;
        for (;;) {
            if (/[\s,]/.test(s[i] || "")) { if (s[i] === "\n") lines++; i++; }
            else if (s.startsWith("//", i) || s.startsWith("/*", i)) {
                const line = s[i + 1] === "/";
                let e = s.indexOf(line ? "\n" : "*/", i + 2);
                if (e < 0) e = s.length;
                note = clean(s.slice(i + 2, e));
                block = block && lines < 2 ? block + "\n" + note : note;
                lines = 0;
                i = line ? e : e + 2;
            } else return;
        }
    }
    function str() {
        const a = i++;
        while (i < s.length && s[i] !== '"') i += s[i] === "\\" ? 2 : 1;
        return JSON.parse(s.slice(a, ++i));
    }
    function value() {
        skip();
        const n = { start: i };
        if (s[i] === "{" || s[i] === "[") {
            const obj = s[i++] === "{";
            n.kids = []; n.obj = obj;
            for (;;) {
                note = ""; block = ""; skip();
                if (i >= s.length) throw new Error("unclosed bracket");
                if (s[i] === (obj ? "}" : "]")) { i++; break; }
                const above = note, full = block;
                let key = n.kids.length;
                if (obj) { key = str(); skip(); if (s[i++] !== ":") throw new Error("expected ':' after " + key); }
                const c = value();
                c.key = key; c.note = c.kids && (c.obj || c.kids.some(k => k.kids)) ? above : full;
                // the comment at the end of the line, and the lines right under it
                const eol = k => { const e = s.indexOf("\n", k); return e < 0 ? s.length : e; };
                const m = /^[ \t]*,?[ \t]*\/\/(.*)/.exec(s.slice(i, eol(i)));
                if (m) {
                    const from = s.lastIndexOf("\n", c.start) + 1, indent = /^\s*/.exec(s.slice(from, c.start))[0].length;
                    const parts = [clean(m[1])];
                    i = eol(i);
                    for (;;) {
                        const more = /^([ \t]*)\/\/(.*)/.exec(s.slice(i + 1, eol(i + 1)));
                        if (!more || more[1].length < indent + 8) break;
                        parts.push(clean(more[2]));
                        i = eol(i + 1);
                    }
                    c.note = parts.join("\n");
                }
                n.kids.push(c);
            }
            n.value = obj ? {} : [];
            n.kids.forEach(c => n.value[c.key] = c.value);
        } else if (s[i] === '"') n.value = str();
        else {
            while (i < s.length && !/[\s,}\]\/]/.test(s[i])) i++;
            n.value = JSON.parse(s.slice(n.start, i));
        }
        n.end = i;
        return n;
    }
    try { return value(); }
    catch (e) { throw new Error(e.message + " (line " + s.slice(0, i).split("\n").length + ")"); }
}

function scanQml(src, root) {
    const found = [], lit = '("(?:[^"\\\\\\n]|\\\\.)*"|-?\\d+(?:\\.\\d+)?|true|false|\\[\\])';
    function each(re, fn) { const r = new RegExp(re, "g"); let m; while ((m = r.exec(src))) fn(m); }
    function add(group, key, d) {
        found.push({ path: [root].concat(group ? group.split(".").concat(key) : [key]), def: JSON.parse(d) });
    }
    const grouped = /function\s+opt\(\s*g\s*,/.test(src);
    const items = /function\s+opt\([^\n]*modelData/.test(src);
    if (grouped) each('\\b(?:opt|num)\\(\\s*"(\\w*)"\\s*,\\s*"(\\w+)"\\s*,\\s*' + lit, m => add(m[1], m[2], m[3]));
    else each('\\bopt\\(\\s*"(\\w+)"\\s*,\\s*' + lit, m => add(items ? "items.*" : "", m[1], m[2]));
    each('\\bfontOpt\\(\\s*"(\\w+)"\\s*,\\s*' + lit, m => add("font", m[1], m[2]));
    each('cfg\\.(\\w+) !== undefined \\? cfg\\.\\w+ : ' + lit, m => add("", m[1], m[2]));
    each('\\bnum\\(cfg\\.(\\w+),\\s*' + lit, m => add("", m[1], m[2]));
    each('cfg\\.(\\w+) (===|!==) (true|false)', m => add("", m[1], String(m[2] === "!==")));
    return found;
}

// a list keeps its look: line by line if it was so, comments stay with their items
function listText(text, n, val) {
    const kids = n.obj ? [] : (n.kids || []), old = text.slice(n.start, n.end);
    if (!kids.length && !n.obj && old.indexOf("\n") >= 0) {
        if (!val.length) return old;
        const pad0 = old.slice(0, -1).split("\n").pop();
        return old.slice(0, -1).replace(/\s+$/, "") + val.map(v => "\n" + pad0 + "  " + JSON.stringify(v)).join(",") + "\n" + pad0 + "]";
    }
    if (!kids.length || old.indexOf("\n") < 0) return "[" + val.map(v => JSON.stringify(v)).join(", ") + "]";
    const parts = kids.map((k, i) => {
        const before = text.slice(i ? kids[i - 1].end : n.start + 1, k.start);
        const after = text.slice(k.end, i < kids.length - 1 ? kids[i + 1].start : n.end - 1).split(/\r?\n/)[0];
        const nl = before.indexOf("\n");
        const tail = /\/[\/*].*$/.exec(after);
        return { json: JSON.stringify(k.value), raw: text.slice(k.start, k.end), lead: nl < 0 ? "" : before.slice(nl), tail: tail ? "  " + tail[0] : "", used: false };
    });
    const pad = (parts.find(p => p.lead) || { lead: "\n" }).lead.split("\n").pop();
    const end = text.slice(kids[kids.length - 1].end, n.end - 1), cut = end.indexOf("\n");
    let out = "[";
    val.forEach((v, i) => {
        const j = JSON.stringify(v), p = parts.find(x => !x.used && x.json === j);
        if (p) p.used = true;
        const comma = i < val.length - 1 ? "," : "";
        out += (p && p.lead ? p.lead : (p && i ? " " : "\n" + pad)) + (p ? p.raw : j) + comma + (p ? p.tail : "");
    });
    return out + (cut < 0 ? (/\/\/.*$/.test(out.split("\n").pop()) ? "\n" : "") : end.slice(cut)) + "]";
}

// the value as it is written in the file, to bring back a list with all its comments
function raw(text, path) {
    let n = parse(text);
    for (const k of path) {
        n = (n.kids || []).find(c => String(c.key) === String(k));
        if (!n) return "";
    }
    return Array.isArray(n.value) ? text.slice(n.start, n.end) : "";
}
function putRaw(text, path, lines) {
    let n = parse(text);
    for (const k of path) {
        n = (n.kids || []).find(c => String(c.key) === String(k));
        if (!n) throw new Error("can't find " + path.join("."));
    }
    return text.slice(0, n.start) + lines + text.slice(n.end);
}

// change one value, touch nothing else. comments are sacred
function set(text, path, val) {
    let n = parse(text), d = 0;
    for (; d < path.length; d++) {
        const c = (n.kids || []).find(k => String(k.key) === String(path[d]));
        if (!c) break;
        n = c;
    }
    if (d === path.length) {
        const list = val && typeof val === "object" && val.length !== undefined;
        return text.slice(0, n.start) + (list ? listText(text, n, Array.from(val)) : JSON.stringify(val)) + text.slice(n.end);
    }
    if (!n.obj) throw new Error("can't add " + path.join("."));
    let v = val;
    for (let k = path.length - 1; k > d; k--) { const o = {}; o[path[k]] = v; v = o; }
    const pad = "  ".repeat(d + 1);
    const add = "\n" + pad + JSON.stringify(path[d]) + ": " + JSON.stringify(v) + (n.kids.length ? "," : "\n");
    const at = n.start + 1 + /^(?:[ \t]*\/\/[^\r\n]*)?/.exec(text.slice(n.start + 1))[0].length;
    return text.slice(0, at) + add + text.slice(at);
}

function rows(text, qml) {
    const tree = parse(text), out = [], seen = {};
    function walk(n, path, gnote) {
        const nested = n.kids && (n.obj || n.kids.some(c => c.kids));
        if (nested) n.kids.forEach(c => walk(c, path.concat(c.key), n.note || ""));
        else {
            const r = { path: path, id: path.join("."), value: n.value, note: n.note || "", gnote: gnote, inFile: true,
                        dec: typeof n.value === "number" ? (text.slice(n.start, n.end).split(".")[1] || "").length : 0 };
            seen[r.id] = r; out.push(r);
        }
    }
    walk(tree, [], "");
    qml.forEach(q => {
        let paths = [q.path];
        const star = q.path.indexOf("*");
        if (star >= 0) {
            const list = (tree.value[q.path[0]] || {}).items || [];
            paths = list.map((x, j) => q.path.map(p => p === "*" ? j : p));
        }
        paths.forEach(p => {
            const id = p.join(".");
            if (seen[id]) { seen[id].def = q.def; return; }
            const r = { path: p, id: id, value: q.def, def: q.def, note: "", gnote: "", inFile: false,
                        dec: typeof q.def === "number" ? (String(q.def).split(".")[1] || "").length : 0 };
            seen[id] = r; out.push(r);
        });
    });
    return out;
}

function choices(note, cur) {
    if (typeof cur !== "string") return [];
    let list = (note.match(/"[\w-]+"/g) || []).map(x => x.slice(1, -1));
    if (list.indexOf(cur) < 0) {
        const m = /[\w-]+(?: \/ [\w-]+)+/.exec(note);
        list = m ? m[0].split(" / ") : [];
    }
    return list.length > 1 && list.indexOf(cur) >= 0 ? list : [];
}
