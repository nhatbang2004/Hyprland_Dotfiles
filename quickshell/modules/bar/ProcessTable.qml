pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.config
import qs.services

Rectangle {
    id: root

    property string query: ""
    property string sortKey: "cpu"        // "name" | "cpu" | "mem" | "pid"
    property bool sortDesc: true
    property string expandedPid: ""
    property string expandedUser: ""
    property string expandedCmd: ""
    property int visibleRows: 7

    readonly property int colCpu: 92
    readonly property int colMem: 108
    readonly property int colPid: 84
    readonly property int colChev: 34

    function reset(key) {
        sortKey = key;
        sortDesc = true;
        expandedPid = "";
        rebuild();
    }

    function sortBy(key) {
        if (sortKey === key) {
            sortDesc = !sortDesc;
        } else {
            sortKey = key;
            sortDesc = key !== "name";
        }
    }

    function toggleExpand(pid) {
        if (expandedPid === pid) {
            expandedPid = "";
            return;
        }
        expandedPid = pid;
        expandedUser = "";
        expandedCmd = "…";
        cmdProc.command = ["ps", "-p", pid, "-o", "user=,args="];
        cmdProc.running = true;
    }

    function rebuild() {
        const q = query.trim().toLowerCase();
        const rows = SysStats.allProcs.filter(p => {
            if (p.name === "ps" || p.name === "top" || p.name === "awk")
                return false;
            return q === "" || p.name.toLowerCase().includes(q) || p.pid === q;
        });

        const cmp = (a, b) => {
            switch (sortKey) {
            case "name":
                return a.name.localeCompare(b.name);
            case "mem":
                return a.rss - b.rss;
            case "pid":
                return Number(a.pid) - Number(b.pid);
            default:
                return a.cpu - b.cpu;
            }
        };
        rows.sort((a, b) => (sortDesc ? -cmp(a, b) : cmp(a, b)) || a.name.localeCompare(b.name));

        const n = Math.min(rows.length, 300);
        for (let i = 0; i < n; i++) {
            const r = rows[i];
            const item = { pid: r.pid, uid: r.uid, name: r.name, cpu: r.cpu, rss: r.rss };
            if (i < model.count)
                model.set(i, item);
            else
                model.append(item);
        }
        if (model.count > n)
            model.remove(n, model.count - n);
    }

    onQueryChanged: rebuild()
    onSortKeyChanged: rebuild()
    onSortDescChanged: rebuild()

    Connections {
        target: SysStats
        function onAllProcsChanged() { root.rebuild(); }
    }

    ListModel { id: model }

    Process {
        id: cmdProc
        stdout: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                const i = t.indexOf(" ");
                root.expandedUser = i < 0 ? t : t.slice(0, i);
                root.expandedCmd = i < 0 ? "" : t.slice(i + 1).trim();
            }
        }
    }

    implicitHeight: body.implicitHeight + 24
    radius: Config.radiusLarge
    color: Config.surface0Color

    ColumnLayout {
        id: body
        anchors.fill: parent
        anchors.margins: 12
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            spacing: 0

            SortHead {
                label: "Name"
                active: root.sortKey === "name"
                desc: root.sortDesc
                onClicked: root.sortBy("name")
            }
            Item { Layout.fillWidth: true }
            Item {
                Layout.preferredWidth: root.colCpu
                Layout.preferredHeight: 30
                SortHead {
                    anchors.centerIn: parent
                    label: "CPU"
                    active: root.sortKey === "cpu"
                    desc: root.sortDesc
                    onClicked: root.sortBy("cpu")
                }
            }
            Item {
                Layout.preferredWidth: root.colMem
                Layout.preferredHeight: 30
                SortHead {
                    anchors.centerIn: parent
                    label: "Memory"
                    active: root.sortKey === "mem"
                    desc: root.sortDesc
                    onClicked: root.sortBy("mem")
                }
            }
            Item {
                Layout.preferredWidth: root.colPid
                Layout.preferredHeight: 30
                SortHead {
                    anchors.centerIn: parent
                    label: "PID"
                    active: root.sortKey === "pid"
                    desc: root.sortDesc
                    onClicked: root.sortBy("pid")
                }
            }
            Item { Layout.preferredWidth: root.colChev }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Config.surface2Color
        }

        ListView {
            Layout.fillWidth: true
            Layout.preferredHeight: root.visibleRows * 48
            clip: true
            spacing: 2
            model: model
            boundsBehavior: Flickable.StopAtBounds

            Text {
                visible: model.count === 0
                anchors.centerIn: parent
                text: SysStats.allProcs.length === 0 ? "Loading…" : "No matching processes"
                color: Config.subtextColor
                font.family: Config.font
                font.pixelSize: 12
            }

            delegate: ProcessRow {
                table: root
                expanded: root.expandedPid === pid
                user: root.expandedUser
                cmd: root.expandedCmd
                onToggled: root.toggleExpand(pid)
                onTerminate: Quickshell.execDetached(["kill", pid])
            }
        }
    }
}
