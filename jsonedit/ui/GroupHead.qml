import QtQuick

// "enabled" of a group lives here as a switch
Rectangle {
    id: g
    property var ed
    property var item
    readonly property var sw: item.sw

    height: ed.fs + 27
    color: ed.cCard
    topLeftRadius: ed.cfg.radius
    topRightRadius: ed.cfg.radius
    bottomLeftRadius: item.tail ? ed.cfg.radius : 0
    bottomRightRadius: bottomLeftRadius

    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onPressed: g.ed.drop(); onClicked: g.ed.fold(g.item.fold) }
    Row {
        anchors { left: parent.left; leftMargin: 14; right: tog.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
        spacing: 9
        Text {
            id: arrow
            text: g.item.open ? "▾" : "▸"
            color: g.ed.cSub; font.family: g.ed.cfg.font; font.pixelSize: g.ed.fs
        }
        Text {
            id: name
            text: g.item.title
            color: g.ed.cAcc; font.family: g.ed.cfg.font; font.pixelSize: g.ed.fs; font.bold: true
        }
        Text {
            width: Math.max(0, parent.width - arrow.width - name.width - 18)
            elide: Text.ElideRight
            text: g.item.note || ""
            color: g.ed.cSub; font.family: g.ed.cfg.font; font.pixelSize: g.ed.fs - 1
            anchors.baseline: name.baseline
        }
    }
    Toggle {
        id: tog
        ed: g.ed
        visible: !!g.sw
        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        on: g.sw ? g.ed.val(g.sw) === true : false
        onToggled: v => g.ed.change(g.sw, v)
    }
}
