pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property int cols: 180
    readonly property int netCols: 240
    readonly property int bandCount: 48

    property var load: []
    property var heat: []
    property int head: 0
    property var rx: new Array(netCols).fill(0)
    property var tx: new Array(netCols).fill(0)
    property int netHead: 0
    property real rxRate: 0
    property real txRate: 0
    property real netPeak: 1

    property real memUsed: 0
    property real memTotal: 1
    property real diskUsed: 0
    property real diskSize: 1

    property var exposed: []
    property var lanOnly: []
    property bool firewall: true

    property bool tunnel: false
    property string relay: ""
    property string relayIp: ""
    property string location: ""
    property string iface: "wg0-mullvad"
    property string netIface: "wlan0"
    property int rtt: -1

    property var randomart: []
    property string fingerprint: ""
    property string kernel: ""
    property string hyprland: ""
    property real uptime: 0
    property var bands: new Array(bandCount).fill(0)

    property var networks: []
    property bool wifiOn: true
    property int notifs: 0
    property bool dnd: false
    property string panelFor: ""

    signal sampled

    function rescan() {
        rescanProc.running = true;
    }

    function connectWifi(ssid) {
        Quickshell.execDetached(["nmcli", "dev", "wifi", "connect", ssid]);
        wifiRefresh.restart();
    }

    function setWifi(on) {
        Quickshell.execDetached(["nmcli", "radio", "wifi", on ? "on" : "off"]);
        wifiOn = on;
        wifiRefresh.restart();
    }

    property var prevCpu: []
    property real prevRx: -1
    property real prevTx: -1

    function human(bytes) {
        if (bytes >= 1048576)
            return (bytes / 1048576).toFixed(1) + " MB/s";
        if (bytes >= 1024)
            return Math.round(bytes / 1024) + " KB/s";
        return Math.round(bytes) + " B/s";
    }

    function sampleCpu() {
        const lines = statFile.text().split("\n");
        const next = [];
        const loads = [];
        for (const line of lines) {
            if (!/^cpu\d/.test(line))
                continue;
            const f = line.trim().split(/\s+/).slice(1, 9).map(Number);
            const total = f.reduce((a, b) => a + b, 0);
            const idle = f[3] + f[4];
            next.push([total, idle]);
        }
        for (let i = 0; i < next.length; i++) {
            const p = prevCpu[i];
            loads.push(p ? Math.max(0, Math.min(1, 1 - (next[i][1] - p[1]) / Math.max(1, next[i][0] - p[0]))) : 0);
        }
        prevCpu = next;
        if (heat.length !== loads.length)
            heat = loads.map(() => new Array(cols).fill(0));
        for (let i = 0; i < loads.length; i++)
            heat[i][head] = loads[i];
        head = (head + 1) % cols;
        load = loads;
    }

    function sampleNet() {
        const r = Number(rxFile.text().trim());
        const t = Number(txFile.text().trim());
        if (isNaN(r) || isNaN(t)) {
            rxRate = 0;
            txRate = 0;
        } else if (prevRx >= 0) {
            rxRate = Math.max(0, r - prevRx);
            txRate = Math.max(0, t - prevTx);
        }
        prevRx = isNaN(r) ? -1 : r;
        prevTx = isNaN(t) ? -1 : t;
        rx[netHead] = rxRate;
        tx[netHead] = txRate;
        netHead = (netHead + 1) % netCols;
        let peak = 65536;
        for (let i = 0; i < netCols; i++)
            peak = Math.max(peak, rx[i], tx[i] * 3);
        netPeak = peak;
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            statFile.reload();
            rxFile.reload();
            txFile.reload();
            root.sampleCpu();
            root.sampleNet();
            root.sampled();
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            memFile.reload();
            upFile.reload();
            const m = memFile.text();
            const total = Number((m.match(/MemTotal:\s+(\d+)/) || [0, 1])[1]);
            const avail = Number((m.match(/MemAvailable:\s+(\d+)/) || [0, 0])[1]);
            root.memTotal = total * 1024;
            root.memUsed = (total - avail) * 1024;
            root.uptime = Number(upFile.text().split(" ")[0]) || 0;
            mullvadProc.running = true;
        }
    }

    Timer {
        interval: 15000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            ssProc.running = true;
            fwProc.running = true;
        }
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            dfProc.running = true;
            routeProc.running = true;
            if (root.relayIp)
                pingProc.running = true;
        }
    }

    FileView {
        id: statFile
        path: "/proc/stat"
        blockLoading: true
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        blockLoading: true
    }

    FileView {
        id: upFile
        path: "/proc/uptime"
        blockLoading: true
    }

    FileView {
        id: rxFile
        path: `/sys/class/net/${root.netIface}/statistics/rx_bytes`
        blockLoading: true
        printErrors: false
    }

    FileView {
        id: txFile
        path: `/sys/class/net/${root.netIface}/statistics/tx_bytes`
        blockLoading: true
        printErrors: false
    }

    Process {
        id: mullvadProc
        command: ["mullvad", "status", "-v"]
        stdout: StdioCollector {
            onStreamFinished: {
                const t = text;
                root.tunnel = /^Connected/.test(t.trim());
                const relay = t.match(/Relay:\s+(\S+)(?:\s+\(([\d.]+):)?/);
                root.relay = relay ? relay[1] : "";
                root.relayIp = relay && relay[2] ? relay[2] : "";
                const loc = t.match(/Visible location:\s+([^.\n]+)/);
                root.location = loc ? loc[1].trim() : "";
                const ifc = t.match(/Tunnel interface:\s+(\S+)/);
                if (ifc)
                    root.iface = ifc[1];
                if (root.tunnel && root.rtt < 0 && root.relayIp)
                    pingProc.running = true;
            }
        }
    }

    Process {
        id: pingProc
        command: ["ping", "-c", "1", "-W", "2", root.relayIp]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/time=([\d.]+)/);
                root.rtt = m ? Math.round(Number(m[1])) : -1;
            }
        }
    }

    Process {
        id: ssProc
        command: ["ss", "-tlnpH"]
        stdout: StdioCollector {
            onStreamFinished: {
                const wild = [];
                const lan = [];
                const seen = {};
                for (const line of text.split("\n")) {
                    const f = line.trim().split(/\s+/);
                    if (f.length < 4)
                        continue;
                    const local = f[3];
                    const cut = local.lastIndexOf(":");
                    const addr = local.slice(0, cut);
                    const port = local.slice(cut + 1);
                    if (addr.startsWith("127.") || addr === "[::1]" || addr.includes("%lo"))
                        continue;
                    const pm = line.match(/users:\(\("([^"]+)"/);
                    const proc = pm ? pm[1] : port === "22" ? "sshd" : "root";
                    const wide = addr === "0.0.0.0" || addr === "*" || addr === "[::]";
                    const key = port + (wide ? "w" : "l");
                    if (seen[key])
                        continue;
                    seen[key] = true;
                    (wide ? wild : lan).push({ port: port, proc: proc });
                }
                wild.sort((a, b) => a.port - b.port);
                lan.sort((a, b) => a.port - b.port);
                root.exposed = wild;
                root.lanOnly = lan.filter(l => !wild.some(w => w.port === l.port));
            }
        }
    }

    Timer {
        id: wifiRefresh
        interval: 2500
        onTriggered: wifiProc.running = true
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            wifiProc.running = true;
            radioProc.running = true;
        }
    }

    Process {
        id: rescanProc
        command: ["nmcli", "dev", "wifi", "rescan"]
        onExited: wifiProc.running = true
    }

    Process {
        id: radioProc
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: root.wifiOn = text.trim() === "enabled"
        }
    }

    Process {
        id: wifiProc
        command: ["nmcli", "-t", "--escape", "no", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "dev", "wifi", "list", "--rescan", "no"]
        stdout: StdioCollector {
            onStreamFinished: {
                const best = {};
                for (const line of text.split("\n")) {
                    const parts = line.split(":");
                    if (parts.length < 4)
                        continue;
                    const ssid = parts.slice(3).join(":");
                    if (!ssid)
                        continue;
                    const n = { active: parts[0] === "*", signal: Number(parts[1]) || 0, secure: parts[2] !== "" && parts[2] !== "--", ssid: ssid };
                    const prev = best[ssid];
                    if (!prev || n.active || (!prev.active && n.signal > prev.signal))
                        best[ssid] = n;
                }
                root.networks = Object.values(best).sort((a, b) => b.active - a.active || b.signal - a.signal);
            }
        }
    }

    Process {
        running: true
        command: ["swaync-client", "-swb"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    const j = JSON.parse(data);
                    root.notifs = Number(j.text) || 0;
                    root.dnd = String(j.alt || "").includes("dnd");
                } catch (e) {}
            }
        }
    }

    Process {
        id: routeProc
        command: ["ip", "route", "show", "table", "main", "default"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/dev (\S+)/);
                if (m && m[1] !== root.netIface) {
                    root.netIface = m[1];
                    root.prevRx = -1;
                }
            }
        }
    }

    Process {
        id: fwProc
        command: ["systemctl", "is-active", "nftables", "ufw", "firewalld"]
        stdout: StdioCollector {
            onStreamFinished: root.firewall = text.split("\n").includes("active")
        }
    }

    Process {
        id: dfProc
        command: ["df", "-B1", "--output=size,used", "/"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split("\n").pop().trim().split(/\s+/).map(Number);
                root.diskSize = f[0] || 1;
                root.diskUsed = f[1] || 0;
            }
        }
    }

    Process {
        running: true
        command: ["ssh-keygen", "-lvf", "/etc/ssh/ssh_host_ed25519_key.pub"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                const fp = lines[0].match(/(SHA256:\S+)/);
                root.fingerprint = fp ? fp[1] : "";
                root.randomart = lines.slice(1);
            }
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "uname -r; hyprctl version | head -1 | awk '{print $2}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.trim().split("\n");
                root.kernel = l[0] || "";
                root.hyprland = l[1] || "";
            }
        }
    }

    Process {
        id: cava
        running: true
        command: ["cava", "-p", Quickshell.shellDir + "/cava.conf"]
        stdout: SplitParser {
            onRead: data => {
                const v = data.split(";");
                const out = new Array(root.bandCount);
                for (let i = 0; i < root.bandCount; i++)
                    out[i] = (Number(v[i]) || 0) / 1000;
                root.bands = out;
            }
        }
        onExited: restartCava.start()
    }

    Timer {
        id: restartCava
        interval: 3000
        onTriggered: cava.running = true
    }
}
