import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

ShellRoot {
    Variants {
        model: Quickshell.screens.filter(s => !Ink.only || s.name === Ink.only)

        Dashboard {}
    }

    Variants {
        model: Quickshell.screens.filter(s => !Ink.only || s.name === Ink.only)

        Bar {}
    }

    Launcher {
        id: launcher
    }

    IpcHandler {
        target: "panel"

        function toggle(): void {
            const name = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
            Sys.panelFor = Sys.panelFor ? "" : name;
            if (Sys.panelFor)
                Sys.rescan();
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            launcher.toggle();
        }

        function open(): void {
            launcher.show();
        }

        function close(): void {
            launcher.close();
        }
    }
}
