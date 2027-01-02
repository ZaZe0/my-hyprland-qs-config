import QtQuick

Column {
    id: cp

    property color value: "#ffffff"
    signal picked(string c)

    property real h: 0
    property real s: 0
    property real v: 1
    property bool mine: false
    spacing: 8

    function load() {
        if (value.hsvHue >= 0)
            h = value.hsvHue;
        s = value.hsvSaturation;
        v = value.hsvValue;
    }
    Component.onCompleted: load()
    onValueChanged: if (!mine)
        load()
    function send() {
        mine = true;
        picked(String(Qt.hsva(h, s, v, value.a)));
        mine = false;
    }

    Rectangle {
        width: cp.width
        height: 110
        radius: 8
        color: Qt.hsva(cp.h, 1, 1, 1)
        Rectangle {
            anchors.fill: parent
            radius: 8
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: "#ffffffff"
                }
                GradientStop {
                    position: 1
                    color: "#00ffffff"
                }
            }
        }
        Rectangle {
            anchors.fill: parent
            radius: 8
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "#00000000"
                }
                GradientStop {
                    position: 1
                    color: "#ff000000"
                }
            }
        }
        Rectangle {
            x: cp.s * parent.width - 7
            y: (1 - cp.v) * parent.height - 7
            width: 14
            height: 14
            radius: 7
            color: "transparent"
            border.width: 2
            border.color: cp.v > 0.6 && cp.s < 0.5 ? "#000000" : "#ffffff"
        }
        MouseArea {
            anchors.fill: parent
            preventStealing: true
            function set(m) {
                cp.s = Math.max(0, Math.min(1, m.x / width));
                cp.v = 1 - Math.max(0, Math.min(1, m.y / height));
                cp.send();
            }
            onPressed: m => set(m)
            onPositionChanged: m => set(m)
        }
    }
    Rectangle {
        width: cp.width
        height: 16
        radius: 8
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: "#ff0000"
            }
            GradientStop {
                position: 0.167
                color: "#ffff00"
            }
            GradientStop {
                position: 0.333
                color: "#00ff00"
            }
            GradientStop {
                position: 0.5
                color: "#00ffff"
            }
            GradientStop {
                position: 0.667
                color: "#0000ff"
            }
            GradientStop {
                position: 0.833
                color: "#ff00ff"
            }
            GradientStop {
                position: 1
                color: "#ff0000"
            }
        }
        Rectangle {
            x: cp.h * parent.width - 3
            y: -2
            width: 6
            height: 20
            radius: 3
            color: "#ffffff"
            border.width: 1
            border.color: "#000000"
        }
        MouseArea {
            anchors.fill: parent
            preventStealing: true
            function set(m) {
                cp.h = Math.max(0, Math.min(0.999, m.x / width));
                cp.send();
            }
            onPressed: m => set(m)
            onPositionChanged: m => set(m)
        }
    }
}
