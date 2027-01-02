import Quickshell.Widgets
import QtQuick

// parts of the player you can't click: the record, the reels, the shade under the text
Item {
    id: dec

    required property var player
    required property var card
    required property var place
    property bool over: false
    readonly property string style: player.style
    readonly property bool spins: card.playing && player.discSpin > 0

    // spins while it plays, freezes in place on pause. like a real one
    component Turn: NumberAnimation {
        from: 0
        to: 360
        duration: Math.max(200, dec.player.discSpin * 1000)
        loops: Animation.Infinite
        running: dec.visible
        paused: running && !dec.spins
    }

    Loader {
        active: !dec.over && dec.style === "vinyl"
        sourceComponent: Item {
            id: disc
            readonly property real d: dec.place.cover.w * 0.94
            property real out: dec.card.playing ? 0.44 : 0.1
            Behavior on out {
                NumberAnimation {
                    duration: dec.player.appearMs * 1.4
                    easing.type: Easing.InOutCubic
                }
            }
            x: art.x + dec.place.cover.w * (0.03 + out) * art.k
            y: art.y + dec.place.cover.w * 0.03 * art.k
            width: d * art.k
            height: width
            QtObject {
                id: art
                readonly property real k: dec.player.part("coverSize", 1)
                readonly property real x: dec.place.cover.x + dec.player.part("coverX", 0) + dec.place.cover.w * (1 - k) / 2
                readonly property real y: dec.place.cover.y + dec.player.part("coverY", 0) + dec.place.cover.w * (1 - k) / 2
            }
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: dec.player.discColor
                Turn on rotation {}
                Repeater {
                    model: 7
                    Rectangle {
                        required property int index
                        anchors.centerIn: parent
                        width: parent.width * (0.94 - index * 0.075)
                        height: width
                        radius: width / 2
                        color: "transparent"
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, index % 2 ? 0.05 : 0.11)
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop {
                            position: 0.0
                            color: Qt.rgba(1, 1, 1, 0.10)
                        }
                        GradientStop {
                            position: 0.35
                            color: "transparent"
                        }
                        GradientStop {
                            position: 0.65
                            color: "transparent"
                        }
                        GradientStop {
                            position: 1.0
                            color: Qt.rgba(1, 1, 1, 0.10)
                        }
                    }
                }
                ClippingRectangle {
                    anchors.centerIn: parent
                    width: parent.width * 0.36
                    height: width
                    radius: width / 2
                    color: dec.card.accent
                    Image {
                        anchors.fill: parent
                        source: dec.card.shownArt
                        sourceSize: Qt.size(160, 160)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 0.04
                    height: width
                    radius: width / 2
                    color: dec.player.cBg
                }
            }
        }
    }

    Loader {
        active: !dec.over && dec.style === "cassette"
        sourceComponent: Item {
            visible: !!dec.place.label
            readonly property var lab: dec.place.label || ({
                x: 0,
                y: 0,
                w: 0,
                h: 0
            })
            readonly property var wnd: dec.place.window || ({
                x: 0,
                y: 0,
                w: 0,
                h: 0
            })
            Rectangle {
                x: parent.lab.x
                y: parent.lab.y
                width: parent.lab.w
                height: parent.lab.h
                radius: 8
                color: dec.player.tint(dec.card.accent, 0.28)
                border.width: 1
                border.color: dec.player.tint(dec.card.accent, 0.5)
            }
            ClippingRectangle {
                id: wind
                x: parent.wnd.x
                y: parent.wnd.y
                width: parent.wnd.w
                height: Math.max(10, parent.wnd.h)
                radius: Math.min(height / 2, 30)
                color: Qt.rgba(0, 0, 0, 0.38)
                Repeater {
                    model: 2
                    Item {
                        id: reel
                        required property int index
                        readonly property real full: index === 0 ? 1 - dec.card.posFrac : dec.card.posFrac
                        readonly property real hub: wind.height * 0.36
                        x: wind.width * (index === 0 ? 0.27 : 0.73)
                        y: wind.height / 2
                        Rectangle {
                            anchors.centerIn: parent
                            width: reel.hub * 1.25 + wind.height * 0.75 * reel.full
                            height: width
                            radius: width / 2
                            color: Qt.darker(dec.player.discColor, 1.1)
                            border.width: 1
                            border.color: Qt.rgba(1, 1, 1, 0.14)
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            width: reel.hub
                            height: width
                            radius: width / 2
                            color: dec.player.tint(dec.player.cText, 0.9)
                            Turn on rotation {}
                            Repeater {
                                model: 3
                                Rectangle {
                                    required property int index
                                    anchors.centerIn: parent
                                    width: parent.width * 0.86
                                    height: parent.width * 0.16
                                    radius: height / 2
                                    rotation: index * 60
                                    color: dec.player.discColor
                                }
                            }
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width * 0.42
                                height: width
                                radius: width / 2
                                color: dec.player.tint(dec.player.cText, 1)
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        visible: dec.over && dec.style === "poster" && dec.player.showCover
        x: dec.place.cover.x
        y: dec.place.cover.y
        width: dec.place.cover.w
        height: dec.place.cover.h
        radius: dec.place.cover.r
        gradient: Gradient {
            GradientStop {
                position: 0.3
                color: "transparent"
            }
            GradientStop {
                position: 0.62
                color: Qt.rgba(0, 0, 0, 0.55)
            }
            GradientStop {
                position: 1.0
                color: Qt.rgba(0, 0, 0, 0.82)
            }
        }
    }
    Rectangle {
        visible: dec.over && dec.style === "circle" && dec.player.showCover
        x: dec.place.cover.x
        y: dec.place.cover.y
        width: dec.place.cover.w
        height: dec.place.cover.h
        radius: width / 2
        color: Qt.rgba(0, 0, 0, 0.5)
    }
}
