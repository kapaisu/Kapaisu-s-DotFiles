import QtQuick

Rectangle {
    id: root

    default property alias content: row.data
    property alias spacing: row.spacing
    property int pad: 16

    implicitWidth: row.implicitWidth + pad * 2
    implicitHeight: 36
    radius: 10
    color: Ink.paper
    border.width: 1
    border.color: Ink.edge

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 20
    }
}
