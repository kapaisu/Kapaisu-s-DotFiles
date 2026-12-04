import QtQuick

Item {
    property string label
    property string note
    property string value
    property color valueColor: Ink.bright

    height: 28

    Rectangle {
        width: parent.width
        height: 1
        color: Ink.rule
    }

    Text {
        y: 10
        text: parent.label
        color: Ink.dim
        font.family: Ink.mono
        font.pixelSize: 14
        font.weight: Font.Medium
    }

    Text {
        y: 10
        anchors.horizontalCenter: parent.horizontalCenter
        text: parent.note
        color: Ink.faint
        font.family: Ink.mono
        font.pixelSize: 13
    }

    Text {
        y: 10
        anchors.right: parent.right
        text: parent.value
        color: parent.valueColor
        font.family: Ink.mono
        font.pixelSize: 14
        font.weight: Font.Medium
    }
}
