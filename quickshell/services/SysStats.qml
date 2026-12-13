pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property int historySize: 400
    readonly property real sampleInterval: 1.5
    readonly property real gpuInterval: 3

    // CPU
    property real cpu: 0
    property var cores: []
    property var cpuHistory: []
    property real cpuTemp: 0
    property var tempHistory: []
    property real cpuMhz: 0
    property string cpuModel: ""
    property string hostname: ""

    // RAM
    property real mem: 0
    property real memUsed: 0
    property real memTotal: 0
    property real memDelta: 0
    property real prevMemUsed: -1
    property real swapUsed: 0
    property real swapTotal: 0
    property var memHistory: []

    property real netDown: 0
    property real netUp: 0
    property var downHistory: []
    property var upHistory: []

    property real diskUsed: 0
    property real diskTotal: 0
    property real diskRead: 0
    property real diskWrite: 0
    property var readHistory: []
    property var writeHistory: []
    property var mounts: []

    property real uptime: 0
    property string loadAvg: ""

    // GPU NVIDIA
    property real gpuUtil: 0
    property real gpuTemp: 0
    property real gpuMemUsed: 0
    property real gpuMemTotal: 0
    property real gpuPower: 0
    property bool gpuAsleep: false
    property bool gpuAvailable: true
    property var gpuHistory: []
    property var gpuTempHistory: []

    property bool detailWanted: false
    property bool procsWanted: false
    property var allProcs: []
    property int procCount: 0
    property string userName: ""
    property string distro: ""

    property var prevCpu: []
    property var prevNet: null
    property var prevDisk: null
    property string tempPath: ""

    function push(arr, v) {
        const a = arr.slice(-(historySize - 1));
        a.push(v);
        return a;
    }

    FileView { id: statFile; path: "/proc/stat"; blockLoading: true }
    FileView { id: memFile; path: "/proc/meminfo"; blockLoading: true }
    FileView { id: netFile; path: "/proc/net/dev"; blockLoading: true }
    FileView { id: diskFile; path: "/proc/diskstats"; blockLoading: true }
    FileView { id: upFile; path: "/proc/uptime"; blockLoading: true }
    FileView { id: loadFile; path: "/proc/loadavg"; blockLoading: true }
    FileView { id: cpuInfoFile; path: "/proc/cpuinfo"; blockLoading: true }
    FileView { id: tempFile; path: root.tempPath; blockLoading: true }

    Timer {
        interval: 1500
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: {
            statFile.reload();
            memFile.reload();
            netFile.reload();
            diskFile.reload();
            upFile.reload();
            loadFile.reload();
            if (root.detailWanted)
                cpuInfoFile.reload();
            if (root.tempPath !== "")
                tempFile.reload();
            root.sample();
        }
    }

    function sample() {
        const lines = statFile.text().split("\n").filter(l => l.startsWith("cpu"));
        const now = lines.map(l => {
            const f = l.trim().split(/\s+/).slice(1).map(Number);
            return [f[3] + (f[4] || 0), f.reduce((a, b) => a + b, 0)];
        });
        if (prevCpu.length === now.length) {
            const use = now.map((v, i) => {
                const di = v[0] - prevCpu[i][0], dt = v[1] - prevCpu[i][1];
                return dt > 0 ? 1 - di / dt : 0;
            });
            cpu = use[0];
            cores = use.slice(1);
            cpuHistory = push(cpuHistory, cpu);
        }
        prevCpu = now;

        if (detailWanted) {
            let sum = 0, n = 0;
            for (const line of cpuInfoFile.text().split("\n")) {
                const m = line.match(/^cpu MHz\s*:\s*([\d.]+)/);
                if (m) {
                    sum += parseFloat(m[1]);
                    n++;
                }
            }
            if (n > 0)
                cpuMhz = sum / n;
        }

        // RAM, swap
        const mi = {};
        for (const l of memFile.text().split("\n")) {
            const m = l.match(/^(\w+):\s+(\d+)/);
            if (m)
                mi[m[1]] = parseInt(m[2]) * 1024;
        }
        if (mi.MemTotal) {
            memTotal = mi.MemTotal;
            memUsed = mi.MemTotal - mi.MemAvailable;
            if (prevMemUsed >= 0)
                memDelta = memUsed - prevMemUsed;
            prevMemUsed = memUsed;
            mem = memUsed / memTotal;
            swapTotal = mi.SwapTotal ?? 0;
            swapUsed = (mi.SwapTotal ?? 0) - (mi.SwapFree ?? 0);
            memHistory = push(memHistory, mem);
        }

        const t = Date.now();

        let rx = 0, tx = 0;
        for (const l of netFile.text().split("\n").slice(2)) {
            const m = l.trim().split(/[:\s]+/);
            if (m.length < 10 || m[0] === "lo" || m[0].startsWith("docker") || m[0].startsWith("veth"))
                continue;
            rx += Number(m[1]);
            tx += Number(m[9]);
        }
        if (prevNet) {
            const dt = (t - prevNet.t) / 1000;
            netDown = Math.max(0, (rx - prevNet.rx) / dt);
            netUp = Math.max(0, (tx - prevNet.tx) / dt);
            downHistory = push(downHistory, netDown);
            upHistory = push(upHistory, netUp);
        }
        prevNet = { rx, tx, t };

        let rs = 0, ws = 0;
        for (const l of diskFile.text().split("\n")) {
            const f = l.trim().split(/\s+/);
            if (f.length < 10 || !/^(sd[a-z]+|vd[a-z]+|xvd[a-z]+|nvme\d+n\d+|mmcblk\d+)$/.test(f[2]))
                continue;
            rs += Number(f[5]) * 512;
            ws += Number(f[9]) * 512;
        }
        if (prevDisk) {
            const dt = (t - prevDisk.t) / 1000;
            diskRead = Math.max(0, (rs - prevDisk.rs) / dt);
            diskWrite = Math.max(0, (ws - prevDisk.ws) / dt);
            readHistory = push(readHistory, diskRead);
            writeHistory = push(writeHistory, diskWrite);
        }
        prevDisk = { rs, ws, t };

        // load, uptime
        const la = loadFile.text().trim().split(/\s+/);
        if (la.length >= 3)
            loadAvg = la.slice(0, 3).join("  ");
        uptime = parseFloat(upFile.text()) || uptime;

        if (tempPath !== "") {
            const v = parseInt(tempFile.text());
            if (!isNaN(v)) {
                cpuTemp = v / 1000;
                tempHistory = push(tempHistory, cpuTemp);
            }
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "grep -m1 'model name' /proc/cpuinfo | cut -d: -f2; cat /proc/sys/kernel/hostname; id -un; (. /etc/os-release 2>/dev/null; echo \"${NAME:-Linux}\"); for h in /sys/class/hwmon/hwmon*; do n=$(cat $h/name); if [ \"$n\" = coretemp ] || [ \"$n\" = k10temp ] || [ \"$n\" = zenpower ] || [ \"$n\" = cpu_thermal ]; then echo $h/temp1_input; break; fi; done; for z in /sys/class/thermal/thermal_zone*; do [ \"$(cat $z/type 2>/dev/null)\" = x86_pkg_temp ] && { echo $z/temp; break; }; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.split("\n");
                root.cpuModel = (l[0] ?? "").trim();
                root.hostname = (l[1] ?? "").trim();
                root.userName = (l[2] ?? "").trim();
                root.distro = (l[3] ?? "").trim();
                root.tempPath = (l[4] ?? "").trim();
            }
        }
    }

    Process {
        id: dfProc
        command: ["df", "-B1", "--output=target,size,used,avail,pcent",
            "-x", "tmpfs", "-x", "devtmpfs", "-x", "squashfs", "-x", "overlay", "-x", "efivarfs"]
        stdout: StdioCollector {
            onStreamFinished: {
                const list = [];
                const seen = {};
                for (const l of text.trim().split("\n").slice(1)) {
                    const f = l.trim().split(/\s+/);
                    if (f.length < 5)
                        continue;
                    const pc = f.pop(), avail = f.pop(), used = f.pop(), size = f.pop();
                    const mount = f.join(" ");
                    const key = size + ":" + used;
                    if (seen[key] && mount !== "/")
                        continue;
                    seen[key] = true;
                    list.push({ mount: mount, size: Number(size), used: Number(used), avail: Number(avail), percent: parseInt(pc) || 0 });
                }
                root.mounts = list;
                const r = list.find(m => m.mount === "/");
                if (r) {
                    root.diskUsed = r.used;
                    root.diskTotal = r.size;
                }
            }
        }
    }
    onDetailWantedChanged: if (detailWanted && !dfProc.running) dfProc.running = true
    Timer {
        interval: 60000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: dfProc.running = true
    }

    readonly property string gpuScript: [
        'for d in /sys/bus/pci/devices/*; do',
        '  if [ "$(cat $d/vendor 2>/dev/null)" = 0x10de ] && [ "$(cut -c1-4 $d/class 2>/dev/null)" = 0x03 ]; then',
        '    [ "$(cat $d/power/runtime_status 2>/dev/null)" = suspended ] && { echo asleep; exit 0; }',
        '  fi',
        'done',
        'command -v nvidia-smi >/dev/null || { echo unavailable; exit 0; }',
        'nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total,power.draw --format=csv,noheader,nounits 2>/dev/null | head -1'
    ].join("\n")

    Process {
        id: gpuProc
        command: ["sh", "-c", root.gpuScript]
        stdout: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t === "asleep") {
                    root.gpuAsleep = true;
                    root.gpuAvailable = true;
                } else if (t === "" || t === "unavailable") {
                    root.gpuAsleep = false;
                    root.gpuAvailable = false;
                } else {
                    const p = t.split(",").map(s => s.trim());
                    root.gpuAsleep = false;
                    root.gpuAvailable = true;
                    root.gpuUtil = (parseFloat(p[0]) || 0) / 100;
                    root.gpuTemp = parseFloat(p[1]) || 0;
                    root.gpuMemUsed = (parseFloat(p[2]) || 0) * 1048576;
                    root.gpuMemTotal = (parseFloat(p[3]) || 0) * 1048576;
                    root.gpuPower = parseFloat(p[4]) || 0;
                    root.gpuHistory = root.push(root.gpuHistory, root.gpuUtil);
                    root.gpuTempHistory = root.push(root.gpuTempHistory, root.gpuTemp);
                }
            }
        }
    }
    Timer {
        interval: 3000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: if (!gpuProc.running) gpuProc.running = true
    }

    readonly property string psScript: [
        'ps -eo pid=,uid=,pcpu=,rss=,comm=',
        'echo ::TOP::',
        "LC_ALL=C top -b -n 2 -d 0.5 | awk '/^ *PID /{n++} n==2 && $1 ~ /^[0-9]+$/ {print $1, $9}'"
    ].join("\n")

    Process {
        id: psProc
        command: ["sh", "-c", root.psScript]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("::TOP::");
                const live = {};
                for (const l of (parts[1] ?? "").split("\n")) {
                    const f = l.trim().split(/\s+/);
                    if (f.length >= 2)
                        live[f[0]] = parseFloat(f[1]) || 0;
                }
                const list = [];
                for (const l of parts[0].split("\n")) {
                    const f = l.trim().split(/\s+/);
                    if (f.length < 5)
                        continue;
                    list.push({
                        pid: f[0],
                        uid: parseInt(f[1]) || 0,
                        cpu: live[f[0]] ?? (parseFloat(f[2]) || 0),
                        rss: parseFloat(f[3]) || 0,
                        name: f.slice(4).join(" ")
                    });
                }
                root.allProcs = list;
                root.procCount = list.length;
            }
        }
    }
    Timer {
        interval: 3000
        repeat: true
        running: root.procsWanted
        triggeredOnStart: true
        onTriggered: if (!psProc.running) psProc.running = true
    }
}
