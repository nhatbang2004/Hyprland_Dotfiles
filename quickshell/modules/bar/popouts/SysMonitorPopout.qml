pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import ".."

// System monitor popout rendered inside the shared bar Popouts panel.
Item {
    id: root

    required property Item popouts
    required property var host
    property bool here: false

    function upTime(sec) {
        const d = Math.floor(sec / 86400), h = Math.floor(sec % 86400 / 3600), m = Math.floor(sec % 3600 / 60);
        return (d > 0 ? d + "d " : "") + h + "h " + m + "m";
    }

    function gbText(bytes) {
        const g = bytes / 1073741824;
        return (g >= 10 ? Math.round(g) : g.toFixed(1)) + " GB";
    }

    function deltaText(bytes) {
        const a = Math.abs(bytes);
        return (bytes >= 0 ? "+" : "-") + (a >= 1073741824 ? (a / 1073741824).toFixed(1) + " GB" : (a / 1048576).toFixed(1) + " MB");
    }

    implicitWidth: 640
    implicitHeight: col.implicitHeight + Theme.padTop + Theme.pad

    onHereChanged: {
        SysStats.procsWanted = here;
        SysStats.detailWanted = here;
        if (here) {
            search.clear();
            table.reset(root.host?.resources?.[0] === "ramUsage" ? "mem" : "cpu");
        }
    }

    ColumnLayout {
        id: col

        x: Theme.pad
        y: Theme.padTop
        width: root.implicitWidth - Theme.pad * 2
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
                Layout.leftMargin: 4
                text: "\uf080"
                color: Config.textColor
                font.family: Config.font
                font.pixelSize: 17
            }
            Text {
                text: "Processes"
                color: Config.textColor
                font.family: Config.font
                font.pixelSize: 17
                font.bold: true
            }
            SearchBox {
                id: search
                Layout.fillWidth: true
                Layout.leftMargin: 8
                popouts: root.popouts
                onTextChanged: table.query = text
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.leftMargin: 4
                implicitWidth: 52
                implicitHeight: 52
                radius: 12
                color: Config.surface0Color

                Text {
                    anchors.centerIn: parent
                    text: "\uf17c"
                    color: Config.accentColor
                    font.family: Config.font
                    font.pixelSize: 24
                }
            }

            ColumnLayout {
                spacing: 1

                Text {
                    text: SysStats.userName || SysStats.hostname || "—"
                    color: Config.textColor
                    font.family: Config.font
                    font.pixelSize: 16
                    font.bold: true
                }
                Text {
                    text: SysStats.distro
                    color: Config.subtextColor
                    font.family: Config.font
                    font.pixelSize: 12
                }
                Text {
                    text: "\uf017  up " + root.upTime(SysStats.uptime) + " • " + SysStats.procCount + " procs"
                    color: Config.subtextColor
                    font.family: Config.font
                    font.pixelSize: 11
                }
            }

            Item { Layout.fillWidth: true }

            StatGauge {
                value: SysStats.cpu
                tone: root.host?.toneFor("cpuUsage") ?? Config.accentColor
                big: Math.round(SysStats.cpu * 100) + "%"
                label: "CPU"
                sub: SysStats.cpuTemp > 0 ? Math.round(SysStats.cpuTemp) + "°" : ""
            }
            StatGauge {
                value: SysStats.mem
                tone: root.host?.toneFor("ramUsage") ?? Config.accentColor
                big: root.gbText(SysStats.memUsed)
                label: "Memory"
                sub: root.deltaText(SysStats.memDelta)
            }
        }

        ProcessTable {
            id: table
            Layout.fillWidth: true
        }
    }
}
