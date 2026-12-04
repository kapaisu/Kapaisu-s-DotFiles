import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win

    required property ShellScreen modelData
    readonly property bool primary: modelData.name === Ink.primary
    readonly property var greys: Array.from({ length: 33 }, (_, i) => {
        const l = Math.round(22 + i * 6.6).toString(16).padStart(2, "0");
        return `#${l}${l}${l}`;
    })

    function pad(n) {
        return String(n).padStart(2, "0");
    }

    function span(sec) {
        const d = Math.floor(sec / 86400), h = Math.floor(sec % 86400 / 3600), m = Math.floor(sec % 3600 / 60);
        return d ? `${d}d ${h}h` : `${h}h ${m}m`;
    }

    screen: modelData
    color: Ink.paper
    WlrLayershell.namespace: "ink-dash"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    Item {
        width: 1920
        height: 1080
        scale: Math.min(win.width / 1920, win.height / 1080)
        transformOrigin: Item.TopLeft

        Row {
            x: 88
            y: win.primary ? 84 : 300
            spacing: 14

            Text {
                text: `${win.pad(clock.hours)}:${win.pad(clock.minutes)}`
                color: Ink.bright
                font.family: Ink.mono
                font.pixelSize: 208
                font.weight: Font.Light
                font.letterSpacing: -12
            }

            Text {
                anchors.baseline: parent.children[0].baseline
                text: win.pad(clock.seconds)
                color: Ink.faint
                font.family: Ink.mono
                font.pixelSize: 64
                font.weight: Font.Light
            }
        }

        Row {
            x: 96
            y: win.primary ? 316 : 532
            spacing: 34

            Text {
                text: Qt.formatDate(clock.date, "dddd d MMMM").toLowerCase()
                color: Ink.dim
                font.family: Ink.mono
                font.pixelSize: 16
            }

            Repeater {
                model: [["up", win.span(Sys.uptime)], ["linux", Sys.kernel], ["hyprland", Sys.hyprland]]

                Text {
                    required property var modelData
                    text: `<span style="color:${Ink.faint}">${modelData[0]}</span> ${modelData[1]}`
                    textFormat: Text.StyledText
                    color: Ink.dim
                    font.family: Ink.mono
                    font.pixelSize: 16
                }
            }
        }

        Randomart {
            x: win.primary ? 1220 : 1060
            y: win.primary ? 70 : 150
            size: win.primary ? 53 : 66
        }

        Item {
            visible: win.primary
            anchors.fill: parent

            Item {
                x: 96
                y: 380
                width: 1040
                height: 270

                Head {
                    width: parent.width
                    label: "cpu"
                    note: `${Sys.load.length} threads, one column per second`
                    value: `${Math.round(Sys.load.reduce((a, b) => a + b, 0) / Math.max(1, Sys.load.length) * 100)}%`
                }

                Canvas {
                    id: cpuCanvas
                    y: 40
                    width: parent.width
                    height: 192
                    renderStrategy: Canvas.Cooperative
                    onPaint: {
                        const g = getContext("2d");
                        g.fillStyle = Ink.paper;
                        g.fillRect(0, 0, width, height);
                        const rows = Sys.heat.length;
                        if (!rows)
                            return;
                        const cw = width / Sys.cols, rh = height / rows;
                        for (let c = 0; c < rows; c++) {
                            const row = Sys.heat[c];
                            for (let i = 0; i < Sys.cols; i++) {
                                const v = row[(Sys.head + i) % Sys.cols];
                                g.fillStyle = v < 0.04 ? "#0d0d0d" : v > 0.85 ? Ink.alert : win.greys[Math.min(32, Math.round(v * 32))];
                                g.fillRect(i * cw, c * rh + 1, cw - 2, rh - 3);
                            }
                        }
                    }
                }

                Row {
                    y: 240
                    width: parent.width

                    Repeater {
                        model: ["-180s", "-120s", "-60s", "now"]

                        Text {
                            required property string modelData
                            required property int index
                            width: index === 3 ? implicitWidth : (parent.width - 30) / 3
                            text: modelData
                            color: Ink.faint
                            font.family: Ink.mono
                            font.pixelSize: 12
                        }
                    }
                }
            }

            Item {
                x: 96
                y: 668
                width: 1040
                height: 190

                Head {
                    width: parent.width
                    label: Sys.netIface
                    note: "down above, up below"
                    value: `${Sys.human(Sys.rxRate)} down  ${Sys.human(Sys.txRate)} up`
                }

                Canvas {
                    id: netCanvas
                    y: 40
                    width: parent.width
                    height: 150
                    renderStrategy: Canvas.Cooperative
                    onPaint: {
                        const g = getContext("2d");
                        const n = Sys.netCols, h = height, w = width;
                        const mid = h * 0.62, step = w / (n - 1), peak = Sys.netPeak;
                        g.fillStyle = Ink.paper;
                        g.fillRect(0, 0, w, h);
                        g.fillStyle = Ink.rule;
                        for (let k = 0; k <= 6; k++)
                            g.fillRect(0, Math.round(k * h / 6), w, 1);
                        const up = i => mid - Math.sqrt(Math.min(1, Sys.rx[(Sys.netHead + i) % n] / peak)) * (mid - 4);
                        const dn = i => mid + Math.sqrt(Math.min(1, Sys.tx[(Sys.netHead + i) % n] * 3 / peak)) * (h - mid - 2);
                        g.beginPath();
                        g.moveTo(0, mid);
                        for (let i = 0; i < n; i++)
                            g.lineTo(i * step, up(i));
                        g.lineTo(w, mid);
                        g.closePath();
                        g.fillStyle = "#1a1a1a";
                        g.fill();
                        g.beginPath();
                        for (let i = 0; i < n; i++)
                            g.lineTo(i * step, up(i));
                        g.strokeStyle = Ink.bright;
                        g.lineWidth = 1.5;
                        g.stroke();
                        g.beginPath();
                        g.moveTo(0, mid);
                        for (let i = 0; i < n; i++)
                            g.lineTo(i * step, dn(i));
                        g.lineTo(w, mid);
                        g.closePath();
                        g.fillStyle = "#3a3a3a";
                        g.fill();
                        g.fillStyle = Ink.focus;
                        g.fillRect(0, mid, w, 1);
                        g.fillStyle = Ink.bright;
                        g.fillRect(w - 6, up(n - 1) - 3, 6, 6);
                    }
                }
            }

            Item {
                x: 1220
                y: 690
                width: 604
                height: 170

                Head {
                    width: parent.width
                    label: "tunnel"
                    note: Sys.tunnel ? "wireguard, quantum resistant" : "no tunnel"
                    value: Sys.tunnel ? (Sys.rtt >= 0 ? `${Sys.rtt} ms` : "connected") : "exposed"
                    valueColor: Sys.tunnel ? Ink.bright : Ink.alert
                }

                Tunnel {
                    y: 44
                    width: parent.width
                    height: 76
                    active: Sys.tunnel
                }

                Repeater {
                    model: [["archlinux", "this machine"], ["wg0", "mullvad"], [Sys.relay || "relay", "relay"], [Sys.location.split(",").pop().trim().toLowerCase() || "exit", "exit"]]

                    Column {
                        required property var modelData
                        required property int index
                        readonly property real cx: [0, 1 / 3, 2 / 3, 1][index] * 604
                        y: 130
                        x: index === 0 ? 0 : index === 3 ? 604 - width : cx - width / 2
                        spacing: 2

                        Text {
                            anchors.horizontalCenter: index === 1 || index === 2 ? parent.horizontalCenter : undefined
                            anchors.right: index === 3 ? parent.right : undefined
                            text: modelData[0]
                            color: Ink.bright
                            font.family: Ink.mono
                            font.pixelSize: 14
                            font.weight: Font.Medium
                        }

                        Text {
                            anchors.horizontalCenter: index === 1 || index === 2 ? parent.horizontalCenter : undefined
                            anchors.right: index === 3 ? parent.right : undefined
                            text: modelData[1]
                            color: Ink.faint
                            font.family: Ink.mono
                            font.pixelSize: 12
                        }
                    }
                }
            }

            Item {
                x: 96
                y: 884
                width: 480
                height: 180

                Head {
                    width: parent.width
                    label: "exposure"
                    note: "all interfaces"
                    value: String(Sys.exposed.length)
                    valueColor: Sys.exposed.length ? Ink.alert : Ink.bright
                }

                Column {
                    y: 42
                    width: parent.width
                    spacing: 8

                    Item {
                        width: parent.width
                        height: 18

                        Text {
                            text: "firewall"
                            color: Ink.ink
                            font.family: Ink.mono
                            font.pixelSize: 14
                        }

                        Text {
                            anchors.right: parent.right
                            text: Sys.firewall ? "running" : "none running"
                            color: Sys.firewall ? Ink.dim : Ink.alert
                            font.family: Ink.mono
                            font.pixelSize: 14
                        }
                    }

                    Repeater {
                        model: Sys.exposed.slice(0, 4).map(e => [e, true]).concat(Sys.lanOnly.slice(0, 1).map(e => [e, false]))

                        Item {
                            required property var modelData
                            width: parent.width
                            height: 18

                            Text {
                                text: `${modelData[0].port}/tcp`
                                color: Ink.ink
                                font.family: Ink.mono
                                font.pixelSize: 14
                            }

                            Text {
                                anchors.right: parent.right
                                text: modelData[1] ? modelData[0].proc : `${modelData[0].proc}, LAN only`
                                color: modelData[1] ? Ink.alert : Ink.dim
                                font.family: Ink.mono
                                font.pixelSize: 14
                            }
                        }
                    }
                }
            }

            Item {
                x: 636
                y: 884
                width: 500
                height: 180

                Head {
                    width: parent.width
                    label: "disk"
                    note: "/"
                    value: `${Math.round(Sys.diskUsed / Sys.diskSize * 100)}%`
                }

                Meter {
                    y: 42
                    width: parent.width
                    fraction: Sys.diskUsed / Sys.diskSize
                    warnAt: 0.8
                }

                Item {
                    y: 70
                    width: parent.width
                    height: 16

                    Text {
                        text: `${Math.round(Sys.diskUsed / 1073741824)}G used`
                        color: Ink.dim
                        font.family: Ink.mono
                        font.pixelSize: 13
                    }

                    Text {
                        anchors.right: parent.right
                        text: `${Math.round((Sys.diskSize - Sys.diskUsed) / 1073741824)}G free`
                        color: Ink.dim
                        font.family: Ink.mono
                        font.pixelSize: 13
                    }
                }

                Item {
                    y: 104
                    width: parent.width
                    height: 18

                    Text {
                        text: "memory"
                        color: Ink.dim
                        font.family: Ink.mono
                        font.pixelSize: 14
                        font.weight: Font.Medium
                    }

                    Text {
                        anchors.right: parent.right
                        text: `${(Sys.memUsed / 1073741824).toFixed(1)}G / ${Math.round(Sys.memTotal / 1073741824)}G`
                        color: Ink.bright
                        font.family: Ink.mono
                        font.pixelSize: 14
                        font.weight: Font.Medium
                    }
                }

                Meter {
                    y: 130
                    width: parent.width
                    fraction: Sys.memUsed / Sys.memTotal
                    warnAt: 0.9
                }
            }

            Item {
                x: 1220
                y: 884
                width: 604
                height: 180

                Head {
                    width: parent.width
                    label: "cava"
                    note: "default sink"
                    value: `${Sys.bandCount} bands`
                }

                Row {
                    y: 42
                    height: 130
                    spacing: 4

                    Repeater {
                        model: Sys.bandCount

                        Rectangle {
                            required property int index
                            readonly property real v: Math.min(1, Sys.bands[index] || 0)
                            anchors.bottom: parent.bottom
                            width: (604 - 4 * (Sys.bandCount - 1)) / Sys.bandCount
                            height: Math.max(3, v * 130)
                            color: v > 0.82 ? Ink.bright : win.greys[Math.min(32, 10 + Math.round(v * 22))]
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: Sys
        enabled: win.primary
        function onSampled() {
            cpuCanvas.requestPaint();
            netCanvas.requestPaint();
        }
    }
}
