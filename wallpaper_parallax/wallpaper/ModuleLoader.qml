import QtQuick

// off means off, the module is not even created
Repeater {
    property bool isOn: true
    property string keys: isOn ? "0" : ""

    model: keys === "" ? [] : keys.split(",")
}
