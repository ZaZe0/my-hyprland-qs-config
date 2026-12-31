import QtQuick
import "../scan.js" as Scan

// name on the left, control on the right, long ones go below
Rectangle {
    id: p
    property var ed
    property var item
    readonly property var row: item.row
    readonly property var v: ed.val(row)
    readonly property string key: String(row.path[row.path.length - 1])
    readonly property bool dirty: ed.changed(row)
    readonly property bool dim: !!item.sw && ed.val(item.sw) === false
    readonly property var options: Scan.choices(row.note, row.value)
    readonly property string kind: {
        const x = row.value, t = typeof x;
        if (t === "boolean") return "bool";
        if (t === "number") return /alpha|opacity/i.test(key) && x >= 0 && x <= 1 ? "unit" : "num";
        if (t === "string") {
            if (options.length) return "choice";
            if (/^#([0-9a-f]{6}|[0-9a-f]{8})$/i.test(x) || (x === "" && /color/i.test(key))) return "color";
            return "text";
        }
        if (x && x.length !== undefined && Array.from(x).every(s => typeof s === "string"))
            return Array.from(x).every(s => s.length <= 32) && key !== "sh" ? "chips" : "lines";
        return "json";
    }
    readonly property bool wide: ["chips", "lines", "json"].indexOf(kind) >= 0 || (kind === "text" && row.value.length > 28)

    height: (wide ? info.height + 8 + ctl.height : Math.max(info.height, ctl.height)) + 18
    color: ed.cCard
    topLeftRadius: item.first ? ed.cfg.radius : 0
    topRightRadius: topLeftRadius
    bottomLeftRadius: item.tail ? ed.cfg.radius : 0
    bottomRightRadius: bottomLeftRadius

    Rectangle { visible: !p.item.first; width: parent.width - 28; x: 14; height: 1; color: p.ed.alpha(p.ed.cText, 0.06) }
    Rectangle { visible: p.dirty; x: 4; y: 10; width: 3; height: parent.height - 20; radius: 2; color: p.ed.cAcc }

    Column {
        id: info
        opacity: p.dim ? 0.45 : 1
        x: 14
        y: p.wide ? 9 : (p.height - height) / 2
        width: (p.wide ? p.width - 28 : p.width - ctl.width - 42) - (p.dirty ? back.width + 8 : 0)
        spacing: 2
        Text {
            width: parent.width; elide: Text.ElideRight
            text: p.key
            color: p.ed.cText; font.family: p.ed.cfg.font; font.pixelSize: p.ed.fs
        }
        Text {
            visible: text !== ""
            width: parent.width; wrapMode: Text.Wrap
            text: (p.row.inFile ? "" : "default, not in the file. ") + p.row.note.replace(/[ \t]{2,}/g, " ")
            color: p.ed.cSub; font.family: p.ed.cfg.font; font.pixelSize: p.ed.fs - 2
        }
    }
    Btn {
        id: back
        ed: p.ed
        visible: p.dirty
        text: "↺"
        tip: "Back to what it was"
        x: (p.wide ? p.width - 14 : ctl.x - 8) - width
        y: p.wide ? 8 : (p.height - height) / 2
        onClicked: p.ed.change(p.row, p.ed.orig[p.row.id])
    }
    Loader {
        id: ctl
        opacity: p.dim ? 0.45 : 1
        x: p.wide ? 14 : p.width - width - 14
        y: p.wide ? info.y + info.height + 8 : (p.height - height) / 2
        width: p.wide ? p.width - 28 : implicitWidth
        sourceComponent: ({ bool: boolC, num: numC, unit: unitC, choice: choiceC, color: colorC,
                            text: textC, chips: chipsC, lines: linesC, json: jsonC })[p.kind]
    }

    Component { id: boolC; Toggle { ed: p.ed; on: p.v === true; onToggled: x => p.ed.change(p.row, x) } }
    Component { id: numC; NumberBox { ed: p.ed; value: Number(p.v); dec: p.row.dec || 0; onChanged: x => p.ed.change(p.row, x) } }
    Component { id: unitC; UnitSlider { ed: p.ed; value: Number(p.v); onChanged: x => p.ed.change(p.row, x) } }
    Component { id: choiceC; Choice { ed: p.ed; options: p.options; value: String(p.v); onChanged: x => p.ed.change(p.row, x) } }
    Component { id: colorC; ColorBox { ed: p.ed; value: String(p.v); onChanged: x => p.ed.change(p.row, x); onPicked: p.ed.pick(p.row) } }
    Component { id: textC; Input { ed: p.ed; implicitWidth: 250; value: String(p.v); onCommitted: t => p.ed.change(p.row, t) } }
    Component { id: chipsC; Chips { ed: p.ed; value: Array.from(p.v); onChanged: x => p.ed.change(p.row, x) } }
    Component { id: linesC; Lines { ed: p.ed; value: Array.from(p.v); onChanged: x => p.ed.change(p.row, x) } }
    Component {
        id: jsonC
        Input {
            ed: p.ed
            value: JSON.stringify(p.v)
            onCommitted: t => {
                try { p.ed.change(p.row, JSON.parse(t)); }
                catch (e) { p.ed.say(p.row.id + ": " + e.message, true); text = value; }
            }
        }
    }
}
