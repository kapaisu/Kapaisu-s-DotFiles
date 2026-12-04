import QtQuick

Row {
    id: root

    property real fraction: 0
    property real warnAt: 1
    readonly property int count: 30

    height: 18
    spacing: 3

    Repeater {
        model: root.count

        Rectangle {
            required property int index
            readonly property bool filled: index < Math.round(root.fraction * root.count)
            width: (root.width - root.spacing * (root.count - 1)) / root.count
            height: root.height
            color: !filled ? "#111111" : index >= Math.round(root.warnAt * root.count) ? Ink.alert : Ink.ink
        }
    }
}
