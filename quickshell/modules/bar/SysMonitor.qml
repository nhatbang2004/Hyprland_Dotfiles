pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services

Rectangle {
    id: root

    property Item popouts: null
    property bool lit: false

    property string style: "gauge"
    property var resources: ["cpuUsage", "ramUsage", "cpuTemp"]
    property bool showIcon: true
    property bool showText: true
    property bool colorizeText: false
    property bool useValueColors: true
    property string ramTextMode: "percentage"
    property bool netShortUnits: true
    property string diskMount: "/"

    readonly property var info: ({
        "cpuUsage": { icon: "\uf2db", warning: 60, danger: 80, max: 100 },
        "cpuTemp": { icon: "\uf2c9", warning: 70, danger: 85, max: 100 },
        "ramUsage": { icon: "󰍛", warning: 75, danger: 90, max: 100 },
        "gpuTemp": { icon: "\uf1b2", warning: 65, danger: 80, max: 100 },
        "diskUsage": { icon: "\uf0a0", warning: 80, danger: 90, max: 100 },
        "networkSpeed": { icon: "\uf0ac", warning: 1e12, danger: 1e12, max: 1000 }
    })

    function mountInfo() {
        return SysStats.mounts.find(m => m.mount === diskMount)
            ?? SysStats.mounts.find(m => m.mount === "/")
            ?? null;
    }

    function value(key) {
        switch (key) {
        case "cpuTemp": return SysStats.cpuTemp;
        case "ramUsage": return SysStats.mem * 100;
        case "gpuTemp": return SysStats.gpuAsleep || !SysStats.gpuAvailable ? 0 : SysStats.gpuTemp;
        case "diskUsage": return mountInfo() ? mountInfo().percent : 0;
        case "networkSpeed": return Math.max(SysStats.netDown, SysStats.netUp) / 1024;
        case "cpuUsage":
        default: return SysStats.cpu * 100;
        }
    }

    function progressFor(key) { return Math.max(0, Math.min(1, value(key) / info[key].max)); }

    function toneFor(key) {
        if (key === "gpuTemp" && (SysStats.gpuAsleep || !SysStats.gpuAvailable))
            return Config.mutedColor;
        if (!useValueColors)
            return Config.accentColor;
        const v = value(key);
        return v >= info[key].danger ? Config.errorColor : v >= info[key].warning ? Config.warningColor : Config.accentColor;
    }

    function formatSpeed(b) {
        if (b >= 1073741824) return (b / 1073741824).toFixed(1) + (netShortUnits ? "G" : " GB/s");
        if (b >= 1048576) return (b / 1048576).toFixed(1) + (netShortUnits ? "M" : " MB/s");
        if (b >= 1024) return Math.round(b / 1024) + (netShortUnits ? "K" : " KB/s");
        return Math.round(b) + (netShortUnits ? "B" : " B/s");
    }

    function textFor(key) {
        switch (key) {
        case "cpuTemp": return SysStats.cpuTemp > 0 ? Math.round(SysStats.cpuTemp) + "°" : "--°";
        case "ramUsage": {
            const p = Math.round(SysStats.mem * 100) + "%";
            const v = (SysStats.memUsed / 1073741824).toFixed(1) + "G";
            return ramTextMode === "value" ? v : ramTextMode === "both" ? p + " · " + v : p;
        }
        case "gpuTemp": return !SysStats.gpuAvailable ? "N/A" : SysStats.gpuAsleep ? "zZ" : Math.round(SysStats.gpuTemp) + "°";
        case "diskUsage": return mountInfo() ? mountInfo().percent + "%" : "--%";
        case "networkSpeed": return "\uf063" + formatSpeed(SysStats.netDown) + " \uf062" + formatSpeed(SysStats.netUp);
        case "cpuUsage":
        default: return Math.round(SysStats.cpu * 100) + "%";
        }
    }

    function reserveFor(key) {
        switch (key) {
        case "ramUsage": return ramTextMode === "value" ? 5 : ramTextMode === "both" ? 10 : 4;
        case "networkSpeed": return netShortUnits ? 11 : 22;
        default: return 4;
        }
    }

    implicitWidth: row.implicitWidth + 24
    implicitHeight: Config.barIslandHeight
    radius: height / 2
    color: Config.barIslands ? Config.surface0Color : "transparent"

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 12

        Repeater {
            model: root.resources
            delegate: MonitorItem {
                required property string modelData
                host: root
                resourceKey: modelData
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.popouts) root.popouts.show("sysmonitor", root)
    }
}
