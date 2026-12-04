import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root

    readonly property real step: 15
    readonly property real radius: 1000
    readonly property real depth: 1500
    readonly property var seed: ["burpsuite", "zaproxy", "binaryninja", "ida", "ilspy", "kitty", "nvim", "code", "brave", "firefox", "mullvad-vpn", "termius", "equicord", "spotify", "obs", "flameshot", "dolphin", "btop", "mpv"]
    property var counts: ({})
    readonly property var apps: DesktopEntries.applications.values.filter(e => !e.noDisplay).sort((a, b) => weight(b) - weight(a) || a.name.localeCompare(b.name))
    property string query: ""
    readonly property var results: {
        const q = query.trim().toLowerCase();
        if (!q)
            return apps;
        const scored = [];
        for (const e of apps) {
            const n = e.name.toLowerCase();
            let s = 0;
            if (n.startsWith(q))
                s = 4;
            else if (n.includes(q))
                s = 3;
            else if ((e.genericName || "").toLowerCase().includes(q) || (e.execString || "").toLowerCase().includes(q))
                s = 2;
            else {
                let i = 0;
                for (const ch of n)
                    if (ch === q[i])
                        i++;
                s = i === q.length ? 1 : 0;
            }
            if (s)
                scored.push([e, s]);
        }
        return scored.sort((a, b) => b[1] - a[1]).map(x => x[0]);
    }
    readonly property bool wraps: results.length >= Math.round(360 / step)
    property int sel: 0
    property real angle: 0
    property bool open: false
    property real openK: 0
    property real fire: 0
    readonly property var current: results[sel] || null

    function weight(e) {
        const used = counts[e.id] || 0;
        const exe = (e.execString || "").split(/\s+/)[0].split("/").pop().replace(/"/g, "");
        const s = seed.indexOf(exe);
        return used * 100 + (s >= 0 ? seed.length - s : 0);
    }

    function toggle() {
        open ? close() : show();
    }

    function show() {
        const name = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
        win.screen = Quickshell.screens.find(s => s.name === (Ink.only || name)) || Quickshell.screens[0];
        input.text = "";
        sel = 0;
        angleAnim.enabled = false;
        angle = -60;
        angleAnim.enabled = true;
        angle = 0;
        fire = 0;
        win.visible = true;
        open = true;
        input.forceActiveFocus();
    }

    function close() {
        open = false;
        hideTimer.restart();
    }

    function select(i) {
        const n = results.length;
        if (!n)
            return;
        let target = i;
        if (wraps)
            target = ((i % n) + n) % n;
        else
            target = Math.max(0, Math.min(n - 1, i));
        let delta = target - sel;
        if (wraps) {
            if (delta > n / 2)
                delta -= n;
            if (delta < -n / 2)
                delta += n;
        }
        sel = target;
        angle += delta * step;
    }

    function launch() {
        if (!current || fireAnim.running)
            return;
        fireAnim.start();
    }

    function degFor(index) {
        const d = index * step - angle;
        if (!wraps)
            return d;
        const period = results.length * step;
        return ((d % period) + period * 1.5) % period - period / 2;
    }

    Behavior on angle {
        id: angleAnim
        NumberAnimation {
            duration: 480
            easing.type: Easing.OutCubic
        }
    }

    Behavior on openK {
        NumberAnimation {
            duration: 320
            easing.type: Easing.OutCubic
        }
    }

    onOpenChanged: openK = open ? 1 : 0

    NumberAnimation {
        id: fireAnim
        target: root
        property: "fire"
        from: 0
        to: 1
        duration: 420
        easing.type: Easing.InCubic
        onFinished: {
            const e = root.current;
            if (e) {
                const c = Object.assign({}, root.counts);
                c[e.id] = (c[e.id] || 0) + 1;
                root.counts = c;
                store.setText(JSON.stringify(c));
                if (e.runInTerminal)
                    Quickshell.execDetached(["kitty", ...e.command]);
                else
                    e.execute();
            }
            root.close();
        }
    }

    FileView {
        id: store
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/ink/launches.json`
        printErrors: false
        atomicWrites: true
        onLoaded: {
            try {
                root.counts = JSON.parse(text());
            } catch (e) {
                root.counts = {};
            }
        }
    }

    Timer {
        id: hideTimer
        interval: 340
        onTriggered: if (!root.open)
            win.visible = false
    }

    PanelWindow {
        id: win

        visible: false
        color: "transparent"
        WlrLayershell.namespace: "ink-launcher"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: root.open && Ink.grab ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: 0.9 * root.openK
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.close()
            onWheel: wheel => root.select(root.sel + (wheel.angleDelta.y < 0 || wheel.angleDelta.x < 0 ? 1 : -1))
        }

        TextInput {
            id: input
            width: 1
            height: 1
            opacity: 0
            focus: true
            onTextChanged: {
                root.query = text;
                root.sel = 0;
                root.angle = 0;
            }
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape)
                    root.close();
                else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down || event.key === Qt.Key_Tab)
                    root.select(root.sel + 1);
                else if (event.key === Qt.Key_Left || event.key === Qt.Key_Up || event.key === Qt.Key_Backtab)
                    root.select(root.sel - 1);
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                    root.launch();
                else
                    return;
                event.accepted = true;
            }
        }

        Item {
            id: stage
            width: 1920
            height: 1080
            scale: Math.min(win.width / 1920, win.height / 1080)
            transformOrigin: Item.TopLeft

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 150 - (1 - root.openK) * 20
                opacity: root.openK
                spacing: 20

                Text {
                    anchors.baseline: queryText.baseline
                    text: "run"
                    color: Ink.faint
                    font.family: Ink.mono
                    font.pixelSize: 24
                }

                Text {
                    id: queryText
                    text: root.query
                    color: Ink.bright
                    font.family: Ink.mono
                    font.pixelSize: 54
                    font.weight: Font.Light
                }

                Rectangle {
                    anchors.verticalCenter: queryText.verticalCenter
                    width: 3
                    height: 52
                    color: Ink.bright

                    SequentialAnimation on opacity {
                        running: root.open
                        loops: Animation.Infinite
                        NumberAnimation { to: 1; duration: 0 }
                        PauseAnimation { duration: 550 }
                        NumberAnimation { to: 0; duration: 0 }
                        PauseAnimation { duration: 550 }
                    }
                }
            }

            Item {
                id: ring
                x: 960
                y: 560
                scale: 0.72 + 0.28 * root.openK

                Repeater {
                    model: win.visible ? root.results : []

                    Item {
                        id: tile

                        required property var modelData
                        required property int index
                        readonly property real deg: root.degFor(index)
                        readonly property real rad: deg * Math.PI / 180
                        readonly property real zz: root.radius * Math.cos(rad) - root.radius
                        readonly property real persp: root.depth / (root.depth - zz)
                        readonly property bool isSel: index === root.sel
                        readonly property real burst: isSel ? root.fire : 0

                        readonly property bool near: win.visible && Math.abs(deg) < 88
                        visible: near
                        width: 230
                        height: 300
                        x: root.radius * Math.sin(rad) * persp - width / 2
                        y: -height / 2 + zz * 0.13 * persp
                        z: 2000 + zz
                        scale: persp * (isSel ? 1.08 : 1) * (1 + burst * 5)
                        opacity: Math.pow(Math.max(0, 1 - Math.abs(deg) / 80), 0.9) * root.openK * (isSel ? 1 - burst : 1 - root.fire)
                        transform: Rotation {
                            origin.x: tile.width / 2
                            origin.y: tile.height / 2
                            axis { x: 0; y: 1; z: 0 }
                            angle: tile.deg * 0.85
                        }

                        Loader {
                            active: tile.near
                            sourceComponent: tileBody
                        }

                        Component {
                            id: tileBody

                            Item {
                        Rectangle {
                            id: card
                            width: tile.width
                            height: tile.height
                            radius: 14
                            color: tile.isSel ? "#111111" : "#070707"
                            border.width: 1
                            border.color: tile.isSel ? Ink.bright : Ink.edge

                            Image {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 58
                                width: 100
                                height: 100
                                sourceSize.width: 128
                                sourceSize.height: 128
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                                source: Quickshell.iconPath(tile.modelData.icon, "application-x-executable")
                                layer.enabled: true
                                layer.effect: MultiEffect {
                                    saturation: tile.isSel ? 0 : -1
                                    brightness: tile.isSel ? 0 : -0.12
                                }
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 194
                                width: 200
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: tile.modelData.name
                                color: tile.isSel ? Ink.bright : Ink.dim
                                font.family: Ink.mono
                                font.pixelSize: 17
                                font.weight: Font.Medium
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 222
                                width: 200
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: (tile.modelData.genericName || "").toLowerCase()
                                color: Ink.faint
                                font.family: Ink.mono
                                font.pixelSize: 13
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: tile.isSel ? root.launch() : root.select(tile.index)
                            }
                        }

                        ShaderEffectSource {
                            id: mirror
                            sourceItem: card
                            visible: false
                        }

                        Item {
                            id: fade
                            width: card.width
                            height: card.height
                            visible: false
                            layer.enabled: true

                            Rectangle {
                                anchors.fill: parent
                                gradient: Gradient {
                                    GradientStop { position: 0; color: "transparent" }
                                    GradientStop { position: 0.6; color: "transparent" }
                                    GradientStop { position: 1; color: "white" }
                                }
                            }
                        }

                        MultiEffect {
                            source: mirror
                            maskEnabled: true
                            maskSource: fade
                            y: card.height + 14
                            width: card.width
                            height: card.height
                            opacity: 0.16
                            transform: Scale {
                                origin.y: card.height / 2
                                yScale: -1
                            }
                        }
                            }
                        }
                    }
                }
            }

            Text {
                visible: root.results.length === 0
                anchors.horizontalCenter: parent.horizontalCenter
                y: 540
                text: "nothing matches"
                color: Ink.faint
                font.family: Ink.mono
                font.pixelSize: 20
                opacity: root.openK
            }

            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 900
                spacing: 8
                opacity: root.openK * (1 - root.fire)

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.current ? root.current.name : ""
                    color: Ink.bright
                    font.family: Ink.mono
                    font.pixelSize: 26
                    font.weight: Font.Medium
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.current ? (root.current.execString || "").replace(/\s+%[a-zA-Z]/g, "") : ""
                    color: Ink.faint
                    font.family: Ink.mono
                    font.pixelSize: 15
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 1030
                text: `${root.results.length} apps   type to search   arrows to turn   enter to launch   esc to close`
                color: Ink.faint
                font.family: Ink.mono
                font.pixelSize: 13
                opacity: root.openK
            }
        }
    }
}
