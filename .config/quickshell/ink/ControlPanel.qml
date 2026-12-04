import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland

PopupWindow {
    id: panel

    property var sink
    property var adapter
    readonly property var paired: Bluetooth.devices.values.filter(d => d.paired || d.connected).sort((a, b) => b.connected - a.connected || a.name.localeCompare(b.name))

    signal dismissed

    implicitWidth: 400
    implicitHeight: body.implicitHeight + 40
    color: "transparent"

    HyprlandFocusGrab {
        windows: [panel]
        active: panel.visible
        onCleared: panel.dismissed()
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Ink.paper
        border.width: 1
        border.color: Ink.edge
    }

    Column {
        id: body
        x: 20
        y: 20
        width: parent.width - 40
        spacing: 22

        Column {
            width: parent.width
            spacing: 10

            Item {
                width: parent.width
                height: 20

                T {
                    text: "wi-fi"
                    color: Ink.bright
                    font.weight: Font.DemiBold
                }

                Toggle {
                    anchors.right: parent.right
                    checked: Sys.wifiOn
                    onToggled: Sys.setWifi(!Sys.wifiOn)
                }
            }

            Repeater {
                model: Sys.wifiOn ? Sys.networks.slice(0, 6) : []

                Rectangle {
                    id: net

                    required property var modelData

                    width: parent.width
                    height: 34
                    radius: 6
                    color: netMouse.containsMouse ? "#111111" : "transparent"

                    Signal {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        strength: net.modelData.signal
                        on: net.modelData.active ? Ink.bright : Ink.dim
                    }

                    T {
                        x: 40
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 150
                        elide: Text.ElideRight
                        text: net.modelData.active ? "*****" : net.modelData.ssid
                        color: net.modelData.active ? Ink.bright : Ink.ink
                        font.weight: net.modelData.active ? Font.Medium : Font.Normal
                    }

                    T {
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: net.modelData.active ? "connected" : net.modelData.secure ? "secured" : "open"
                        color: net.modelData.active ? Ink.bright : Ink.faint
                        font.pixelSize: 12
                    }

                    MouseArea {
                        id: netMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (!net.modelData.active)
                            Sys.connectWifi(net.modelData.ssid)
                    }
                }
            }

            T {
                visible: !Sys.wifiOn
                text: "wi-fi is off"
                color: Ink.faint
            }
        }

        Column {
            width: parent.width
            spacing: 10

            Item {
                width: parent.width
                height: 20

                T {
                    text: "bluetooth"
                    color: Ink.bright
                    font.weight: Font.DemiBold
                }

                Toggle {
                    anchors.right: parent.right
                    checked: !!panel.adapter && panel.adapter.enabled
                    onToggled: if (panel.adapter)
                        panel.adapter.enabled = !panel.adapter.enabled
                }
            }

            Repeater {
                model: panel.adapter && panel.adapter.enabled ? panel.paired.slice(0, 5) : []

                Rectangle {
                    id: dev

                    required property var modelData

                    width: parent.width
                    height: 34
                    radius: 6
                    color: devMouse.containsMouse ? "#111111" : "transparent"

                    Rectangle {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: 7
                        height: 7
                        color: dev.modelData.connected ? Ink.bright : "transparent"
                        border.width: dev.modelData.connected ? 0 : 1
                        border.color: Ink.faint
                    }

                    T {
                        x: 40
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 170
                        elide: Text.ElideRight
                        text: dev.modelData.name
                        color: dev.modelData.connected ? Ink.bright : Ink.ink
                    }

                    T {
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: dev.modelData.state === BluetoothDeviceState.Connecting ? "connecting" : dev.modelData.connected ? (dev.modelData.batteryAvailable ? `${Math.round(dev.modelData.battery * 100)}%  connected` : "connected") : "paired"
                        color: dev.modelData.connected ? Ink.bright : Ink.faint
                        font.pixelSize: 12
                    }

                    MouseArea {
                        id: devMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: dev.modelData.connected = !dev.modelData.connected
                    }
                }
            }

            T {
                visible: !panel.adapter || !panel.adapter.enabled
                text: "bluetooth is off"
                color: Ink.faint
            }

            T {
                visible: !!panel.adapter && panel.adapter.enabled && panel.paired.length === 0
                text: "no paired devices"
                color: Ink.faint
            }
        }

        Column {
            width: parent.width
            spacing: 12

            Item {
                width: parent.width
                height: 20

                T {
                    text: "volume"
                    color: Ink.bright
                    font.weight: Font.DemiBold
                }

                T {
                    anchors.right: parent.right
                    text: panel.sink && panel.sink.audio ? (panel.sink.audio.muted ? "muted" : `${Math.round(panel.sink.audio.volume * 100)}`) : ""
                    color: Ink.ink
                }
            }

            Item {
                id: slider
                width: parent.width
                height: 18
                readonly property real value: panel.sink && panel.sink.audio ? Math.min(1, panel.sink.audio.volume) : 0

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 4
                    radius: 2
                    color: "#262626"
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width * slider.value
                    height: 4
                    radius: 2
                    color: panel.sink && panel.sink.audio && panel.sink.audio.muted ? Ink.faint : Ink.bright
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.max(0, Math.min(parent.width - width, parent.width * slider.value - width / 2))
                    width: 14
                    height: 14
                    radius: 7
                    color: Ink.bright
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    function set(x) {
                        if (panel.sink && panel.sink.audio)
                            panel.sink.audio.volume = Math.max(0, Math.min(1, x / width));
                    }
                    onPressed: mouse => set(mouse.x)
                    onPositionChanged: mouse => set(mouse.x)
                }
            }
        }

        Row {
            spacing: 22

            Repeater {
                model: [["network settings", "nm-connection-editor"], ["bluetooth", "blueman-manager"], ["sound", "pavucontrol"]]

                T {
                    required property var modelData
                    text: modelData[0]
                    color: linkMouse.containsMouse ? Ink.bright : Ink.faint
                    font.pixelSize: 12

                    MouseArea {
                        id: linkMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Quickshell.execDetached([parent.modelData[1]]);
                            panel.dismissed();
                        }
                    }
                }
            }
        }
    }
}
