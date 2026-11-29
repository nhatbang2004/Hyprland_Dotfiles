pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property real level: 0
    property bool available: false
    property real pending: -1

    function refresh() {
        if (!getProc.running && !setProc.running && pending < 0)
            getProc.running = true;
    }

    function setLevel(v) {
        level = Math.max(0.05, Math.min(1, v));
        pending = level;
        if (!setProc.running)
            apply();
    }

    function change(pct) {
        setLevel(level + pct / 100);
    }

    function apply() {
        const t = pending;
        pending = -1;
        setProc.command = ["brightnessctl", "-c", "backlight", "set", Math.round(t * 100) + "%"];
        setProc.running = true;
    }

    Process {
        id: getProc
        command: ["brightnessctl", "-c", "backlight", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim().split("\n")[0].split(",");
                if (p.length >= 5 && parseInt(p[4]) > 0) {
                    if (root.pending < 0 && !setProc.running)
                        root.level = parseInt(p[2]) / parseInt(p[4]);
                    root.available = true;
                } else {
                    root.available = false;
                }
            }
        }
    }

    Process {
        id: setProc
        onExited: {
            if (root.pending >= 0)
                root.apply();
            else
                root.refresh();
        }
    }

    Timer {
        interval: 4000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
