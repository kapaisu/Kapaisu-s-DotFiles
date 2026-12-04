pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property color paper: "#000000"
    readonly property color sheet: "#0a0a0a"
    readonly property color rule: "#141414"
    readonly property color edge: "#1c1c1c"
    readonly property color focus: "#4d4d4d"
    readonly property color faint: "#555555"
    readonly property color dim: "#8a8a8a"
    readonly property color ink: "#c6c6c6"
    readonly property color bright: "#ededed"
    readonly property color alert: "#e5484d"
    readonly property string mono: "IBM Plex Mono"
    readonly property string primary: Quickshell.env("INK_PRIMARY") || "HDMI-A-1"
    readonly property string only: Quickshell.env("INK_SCREEN") || ""
    readonly property bool grab: !Quickshell.env("INK_NOGRAB")
}
