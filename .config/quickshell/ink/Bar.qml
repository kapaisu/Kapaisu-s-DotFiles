import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Wayland

PanelWindow {
    id: bar

    required property ShellScreen modelData
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(modelData)
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var btConnected: Bluetooth.devices.values.filter(d => d.connected)
    readonly property var wifi: Sys.networks.find(n => n.active) || null
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) || null
    readonly property bool panelOpen: Sys.panelFor === modelData.name

    function pad(n) {
        return String(n).padStart(2, "0");
    }

    screen: modelData
    color: "transparent"
    implicitHeight: 50
    WlrLayershell.namespace: "ink-bar"
    WlrLayershell.layer: WlrLayer.Top
    exclusiveZone: 44
    anchors.top: true
    anchors.left: true
    anchors.right: true

    PwObjectTracker {
        objects: [bar.sink]
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    Island {
        id: leftIsland
        x: 12
        y: 10
        spacing: 18

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 8
                height: 8
                color: Ink.bright
            }

            T {
                text: "archlinux"
                color: Ink.bright
                font.weight: Font.DemiBold
            }
        }

        Item {
            id: ws

            readonly property int slot: 28
            readonly property var ids: {
                const own = Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === bar.monitor).map(w => w.id);
                const act = bar.monitor && bar.monitor.activeWorkspace ? bar.monitor.activeWorkspace.id : -1;
                if (act > 0 && !own.includes(act))
                    own.push(act);
                return own.sort((a, b) => a - b);
            }
            readonly property int active: bar.monitor && bar.monitor.activeWorkspace ? bar.monitor.activeWorkspace.id : -1
            readonly property real target: Math.max(0, ids.indexOf(active)) * slot + 2
            property real lead: target
            property real tail: target
            property bool forward: true

            onTargetChanged: {
                forward = target >= lead;
                lead = target;
                tail = target;
            }

            anchors.verticalCenter: parent.verticalCenter
            width: ids.length * slot
            height: 24

            Behavior on lead {
                NumberAnimation {
                    duration: ws.forward ? 160 : 320
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on tail {
                NumberAnimation {
                    duration: ws.forward ? 320 : 160
                    easing.type: Easing.OutCubic
                }
            }

            Rectangle {
                visible: ws.ids.includes(ws.active)
                x: Math.min(ws.lead, ws.tail)
                width: Math.abs(ws.lead - ws.tail) + ws.slot - 4
                height: 24
                radius: 6
                color: Ink.bright
            }

            Repeater {
                model: ws.ids

                Item {
                    id: slotItem

                    required property int modelData
                    required property int index
                    readonly property var workspace: Hyprland.workspaces.values.find(w => w.id === modelData)
                    readonly property int windows: workspace && workspace.toplevels ? workspace.toplevels.values.length : 0
                    readonly property bool current: modelData === ws.active

                    x: index * ws.slot
                    width: ws.slot
                    height: 24

                    T {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 3
                        text: slotItem.modelData
                        color: slotItem.current ? Ink.paper : slotItem.windows ? Ink.ink : Ink.faint
                        font.weight: slotItem.current ? Font.DemiBold : Font.Normal

                        Behavior on color {
                            ColorAnimation {
                                duration: 160
                            }
                        }
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                        spacing: 2

                        Repeater {
                            model: Math.min(3, slotItem.windows)

                            Rectangle {
                                width: 3
                                height: 2
                                color: slotItem.current ? Ink.paper : Ink.faint
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${slotItem.modelData} })`)
                    }
                }
            }
        }
    }

    Island {
        id: centerIsland
        readonly property real gapStart: leftIsland.x + leftIsland.width
        x: Math.round(gapStart + (rightRow.x - gapStart - width) / 2)
        y: 10
        spacing: 16
        pad: 20

        Row {
            anchors.verticalCenter: parent.verticalCenter
            visible: !!bar.player
            spacing: 12

            Row {
                anchors.verticalCenter: parent.verticalCenter
                height: 16
                spacing: 2

                Repeater {
                    model: 10

                    Rectangle {
                        required property int index
                        anchors.bottom: parent.bottom
                        width: 3
                        height: 2 + Math.min(1, Sys.bands[index * 4] || 0) * 14
                        color: Ink.bright
                    }
                }
            }

            T {
                width: Math.min(implicitWidth, 260)
                elide: Text.ElideRight
                text: bar.player ? [bar.player.trackArtist, bar.player.trackTitle].filter(x => x).join("  ") : ""
                color: Ink.ink
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 14
                color: Ink.edge
            }
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            T {
                text: `${bar.pad(clock.hours)}:${bar.pad(clock.minutes)}`
                color: Ink.bright
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }

            T {
                anchors.baseline: parent.children[0].baseline
                text: bar.pad(clock.seconds)
                color: Ink.faint
                font.pixelSize: 11
            }
        }

        T {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDate(clock.date, "ddd d MMM").toLowerCase()
            color: Ink.dim
        }

        T {
            anchors.verticalCenter: parent.verticalCenter
            text: `utc ${bar.pad(clock.date.getUTCHours())}:${bar.pad(clock.date.getUTCMinutes())}`
            color: Ink.faint
        }
    }

    Row {
        id: rightRow
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 10
        spacing: 8

        Island {
            spacing: 18

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                T {
                    text: "cpu"
                    color: Ink.faint
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    height: 16
                    spacing: 2

                    Repeater {
                        model: Sys.load.length

                        Rectangle {
                            required property int index
                            readonly property real v: Sys.load[index] || 0
                            anchors.bottom: parent.bottom
                            width: 3
                            height: 2 + v * 14
                            color: v > 0.85 ? Ink.alert : Ink.bright

                            Behavior on height {
                                NumberAnimation {
                                    duration: 300
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                    }
                }
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                T {
                    text: "rx"
                    color: Ink.faint
                }

                Canvas {
                    id: spark
                    anchors.verticalCenter: parent.verticalCenter
                    width: 64
                    height: 16
                    onPaint: {
                        const g = getContext("2d");
                        g.clearRect(0, 0, width, height);
                        const n = 32, step = width / (n - 1);
                        const at = i => Sys.rx[(Sys.netHead - n + i + Sys.netCols) % Sys.netCols];
                        let peak = 1;
                        for (let i = 0; i < n; i++)
                            peak = Math.max(peak, at(i));
                        g.beginPath();
                        g.moveTo(0, height);
                        for (let i = 0; i < n; i++)
                            g.lineTo(i * step, height - 1 - Math.sqrt(at(i) / peak) * (height - 2));
                        g.lineTo(width, height);
                        g.closePath();
                        g.fillStyle = "#2e2e2e";
                        g.fill();
                        g.beginPath();
                        for (let i = 0; i < n; i++)
                            g.lineTo(i * step, height - 1 - Math.sqrt(at(i) / peak) * (height - 2));
                        g.strokeStyle = Ink.bright;
                        g.lineWidth = 1.2;
                        g.stroke();
                    }

                    Connections {
                        target: Sys
                        function onSampled() {
                            spark.requestPaint();
                        }
                    }
                }

                T {
                    width: 62
                    text: Sys.human(Sys.rxRate).replace("/s", "")
                    color: Ink.ink
                }
            }
        }

        Island {
            spacing: 14
            border.color: Sys.tunnel && Sys.firewall && !Sys.exposed.length ? Ink.edge : "#3a1416"

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 7
                    height: 7
                    color: Sys.tunnel ? Ink.bright : "transparent"
                    border.width: Sys.tunnel ? 0 : 1.5
                    border.color: Ink.alert
                }

                T {
                    text: Sys.tunnel ? Sys.relay.replace(/-wg-.*/, "") : "exposed"
                    color: Sys.tunnel ? Ink.ink : Ink.alert
                }

                T {
                    visible: Sys.tunnel && Sys.rtt >= 0
                    text: `${Sys.rtt}ms`
                    color: Ink.faint
                }
            }

            T {
                anchors.verticalCenter: parent.verticalCenter
                visible: !Sys.firewall
                text: "fw off"
                color: Ink.alert
            }

            T {
                anchors.verticalCenter: parent.verticalCenter
                visible: Sys.exposed.length > 0
                text: `${Sys.exposed.length} open`
                color: Ink.alert
            }
        }

        Island {
            id: status
            spacing: 18
            color: bar.panelOpen ? "#141414" : statusHover.hovered ? "#0b0b0b" : Ink.paper
            border.color: bar.panelOpen ? Ink.focus : statusHover.hovered ? "#2a2a2a" : Ink.edge

            Behavior on color {
                ColorAnimation {
                    duration: 120
                }
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Signal {
                    anchors.verticalCenter: parent.verticalCenter
                    strength: Sys.wifiOn && bar.wifi ? bar.wifi.signal : 0
                }

                T {
                    text: !Sys.wifiOn ? "off" : bar.wifi ? "*****" : "none"
                    color: bar.wifi ? Ink.ink : Ink.faint
                }
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                T {
                    text: "bt"
                    color: Ink.faint
                }

                T {
                    text: !bar.adapter || !bar.adapter.enabled ? "off" : bar.btConnected.length ? bar.btConnected[0].name : "on"
                    color: bar.adapter && bar.adapter.enabled ? Ink.ink : Ink.faint
                }
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                T {
                    text: "vol"
                    color: Ink.faint
                }

                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 44
                    height: 4

                    Rectangle {
                        anchors.fill: parent
                        radius: 2
                        color: "#262626"
                    }

                    Rectangle {
                        width: parent.width * Math.min(1, bar.sink && bar.sink.audio ? bar.sink.audio.volume : 0)
                        height: parent.height
                        radius: 2
                        color: bar.sink && bar.sink.audio && bar.sink.audio.muted ? Ink.faint : Ink.bright

                        Behavior on width {
                            NumberAnimation {
                                duration: 120
                            }
                        }
                    }
                }

                T {
                    width: 28
                    text: bar.sink && bar.sink.audio ? (bar.sink.audio.muted ? "mute" : Math.round(bar.sink.audio.volume * 100)) : ""
                    color: Ink.ink
                }
            }
        }

        Island {
            spacing: 4
            pad: 8
            visible: SystemTray.items.values.length > 0

            Repeater {
                model: SystemTray.items

                Item {
                    id: trayItem

                    required property var modelData

                    width: 26
                    height: 26

                    Rectangle {
                        anchors.fill: parent
                        radius: 6
                        color: trayMouse.containsMouse ? "#161616" : "transparent"
                    }

                    Image {
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        sourceSize.width: 32
                        sourceSize.height: 32
                        source: trayItem.modelData.icon
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            saturation: trayMouse.containsMouse ? 0 : -1
                            brightness: trayMouse.containsMouse ? 0 : 0.1
                        }
                    }

                    MouseArea {
                        id: trayMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => {
                            const p = trayItem.mapToItem(bar.contentItem, 0, trayItem.height + 10);
                            if (mouse.button === Qt.RightButton || trayItem.modelData.onlyMenu)
                                trayItem.modelData.display(bar, p.x, p.y);
                            else if (mouse.button === Qt.MiddleButton)
                                trayItem.modelData.secondaryActivate();
                            else
                                trayItem.modelData.activate();
                        }
                        onWheel: wheel => trayItem.modelData.scroll(wheel.angleDelta.y, false)
                    }
                }
            }
        }

        Island {
            id: msg
            spacing: 8

            T {
                anchors.verticalCenter: parent.verticalCenter
                text: "msg"
                color: Ink.faint
            }

            T {
                anchors.verticalCenter: parent.verticalCenter
                text: Sys.dnd ? "quiet" : String(Sys.notifs)
                color: Sys.notifs > 0 ? Ink.bright : Ink.faint
            }
        }
    }

    MouseArea {
        parent: status
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onContainsMouseChanged: statusHover.hovered = containsMouse
        onClicked: {
            Sys.panelFor = bar.panelOpen ? "" : bar.modelData.name;
            if (bar.panelOpen)
                Sys.rescan();
        }
        onWheel: wheel => {
            if (!bar.sink || !bar.sink.audio)
                return;
            bar.sink.audio.volume = Math.max(0, Math.min(1, bar.sink.audio.volume + (wheel.angleDelta.y > 0 ? 0.02 : -0.02)));
        }
    }

    MouseArea {
        parent: msg
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => Quickshell.execDetached(["swaync-client", mouse.button === Qt.RightButton ? "-d" : "-t", "-sw"])
    }

    QtObject {
        id: statusHover
        property bool hovered: false
    }

    ControlPanel {
        anchor.item: status
        anchor.rect.y: status.height + 8
        anchor.rect.x: status.width - width
        visible: bar.panelOpen
        sink: bar.sink
        adapter: bar.adapter
        onDismissed: Sys.panelFor = ""
    }
}
