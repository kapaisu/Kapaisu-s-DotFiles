import QtQuick

Item {
    id: root

    property bool checked: false

    signal toggled

    width: 34
    height: 18

    Rectangle {
        anchors.fill: parent
        radius: 9
        color: root.checked ? Ink.bright : "#1c1c1c"

        Behavior on color {
            ColorAnimation {
                duration: 140
            }
        }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: root.checked ? root.width - width - 3 : 3
        width: 12
        height: 12
        radius: 6
        color: root.checked ? Ink.paper : Ink.faint

        Behavior on x {
            NumberAnimation {
                duration: 160
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
