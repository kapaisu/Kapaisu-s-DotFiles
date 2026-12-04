import QtQuick

Item {
    id: root

    property bool active: true
    property real t: 0
    readonly property real mid: height / 2
    readonly property real tube: 17
    readonly property var xs: [10, width / 3, width * 2 / 3, width - 10]
    readonly property var lanes: [
        { from: 0, to: 1, y: 0, n: 4, speed: 0.00018, size: 4, color: "#6a6a6a", dir: 1 },
        { from: 1, to: 2, y: -7, n: 9, speed: 0.00042, size: 5, color: "#8a8a8a", dir: 1 },
        { from: 1, to: 2, y: 7, n: 14, speed: 0.00055, size: 6, color: "#ededed", dir: -1 },
        { from: 2, to: 3, y: 0, n: 5, speed: 0.00022, size: 4, color: "#555555", dir: 1 }
    ]
    readonly property var packets: {
        const out = [];
        lanes.forEach((l, li) => {
            for (let i = 0; i < l.n; i++)
                out.push({ lane: li, offset: (i + Math.random() * 0.6) / l.n });
        });
        return out;
    }

    Timer {
        interval: 33
        repeat: true
        running: root.active && root.visible
        onTriggered: root.t += interval
    }

    Rectangle {
        x: root.xs[0]
        y: root.mid - 1
        width: root.xs[1] - root.xs[0]
        height: 1
        color: "#2a2a2a"
    }

    Rectangle {
        x: root.xs[1]
        y: root.mid - root.tube
        width: root.xs[2] - root.xs[1]
        height: root.tube * 2
        color: "#0a0a0a"
        border.width: 0

        Rectangle {
            width: parent.width
            height: 1
            color: "#3a3a3a"
        }

        Rectangle {
            y: parent.height - 1
            width: parent.width
            height: 1
            color: "#3a3a3a"
        }
    }

    Repeater {
        model: Math.max(0, Math.ceil((root.xs[3] - root.xs[2]) / 7))

        Rectangle {
            required property int index
            x: root.xs[2] + index * 7
            y: root.mid - 1
            width: 3.5
            height: 1
            color: "#2a2a2a"
        }
    }

    Repeater {
        model: root.active ? root.packets : []

        Rectangle {
            required property var modelData
            readonly property var lane: root.lanes[modelData.lane]
            readonly property real p: {
                const q = (modelData.offset + root.t * lane.speed) % 1;
                return lane.dir < 0 ? 1 - q : q;
            }
            width: lane.size
            height: lane.size
            color: lane.color
            x: root.xs[lane.from] + (root.xs[lane.to] - root.xs[lane.from]) * p - width / 2
            y: root.mid + lane.y - height / 2
        }
    }

    Rectangle {
        x: root.xs[0] - 8
        y: root.mid - 8
        width: 16
        height: 16
        color: Ink.bright
    }

    Rectangle {
        x: root.xs[1] - 4
        y: root.mid - root.tube - 5
        width: 8
        height: root.tube * 2 + 10
        color: Ink.dim
    }

    Rectangle {
        x: root.xs[2] - 4
        y: root.mid - root.tube - 5
        width: 8
        height: root.tube * 2 + 10
        color: root.active ? Ink.bright : Ink.alert
    }

    Rectangle {
        x: root.xs[3] - 7
        y: root.mid - 7
        width: 14
        height: 14
        color: "transparent"
        border.width: 2
        border.color: Ink.faint
    }
}
