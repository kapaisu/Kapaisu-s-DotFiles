import QtQuick

Row {
    id: root

    property int strength: 0
    property color on: Ink.bright
    property color off: "#262626"

    spacing: 2
    height: 12

    Repeater {
        model: 4

        Rectangle {
            required property int index
            anchors.bottom: parent.bottom
            width: 3
            height: 3 + index * 3
            color: root.strength > index * 25 ? root.on : root.off
        }
    }
}
