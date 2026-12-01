pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.config
import qs.services
import "popouts"

// Taller than the bar so popouts can grow out of it; input passes through
// everywhere except the bar and the open panel
PanelWindow {
    id: root

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Config.barHeight + 600
    exclusiveZone: Config.barHeight
    color: "transparent"

    WlrLayershell.namespace: "qs-bar"
    WlrLayershell.keyboardFocus: popouts.pinned ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    mask: Region {
        item: bar
        Region { item: popouts.hitbox }
    }

    readonly property var triggers: [
        { name: "sysmonitor", item: sysMonitor },
        { name: "network", item: network },
        { name: "bluetooth", item: bluetooth },
        { name: "battery", item: battery },
        { name: "volume", item: volume },
        { name: "calendar", item: clock },
        { name: "notifications", item: notif },
        { name: "power", item: power }
    ]

    // Hit zones hug the items: the gaps between them are neutral, so a diagonal
    // move towards the open panel doesn't clip a neighbour
    function within(item, x) {
        if (!item || !item.visible)
            return false;
        const left = item.mapToItem(null, 0, 0).x - 4;
        return x >= left && x <= left + item.width + 8;
    }

    function triggerAt(x) {
        return triggers.find(t => within(t.item, x)) ?? null;
    }

    function itemAt(x) {
        for (const item of [launcher, workspaces, sysMonitor, ...rightRow.children, clock])
            if (within(item, x))
                return item;
        return null;
    }

    property var pending: null
    readonly property Item popoutPanel: popouts

    // Trigger under the pointer, for the hover pill
    property Item hovered: null
    readonly property Item litItem: triggers.find(t => t.name === popouts.current)?.item ?? null
    // While a panel is open the pill marks its item, so it moves together with the panel
    // The clock is a pill of its own and lights up by itself
    readonly property Item pillItem: {
        const item = popouts.open ? litItem : hovered;
        return item === clock ? null : item;
    }

    function track() {
        if (!hover.hovered || hover.point.position.y >= Theme.barHeight)
            hovered = null;
        if (!hover.hovered) {
            pending = null;
            return popouts.leave();
        }
        const p = hover.point.position;
        if (p.y >= Theme.barHeight) {
            pending = null;
            return popouts.stay();
        }
        const t = triggerAt(p.x);
        hovered = t?.item ?? itemAt(p.x);
        if (!t) {
            const item = itemAt(p.x);
            pending = null;
            // Gaps inside active bar rows keep the panel; anything else closes it.
            const rows = [leftRow, rightRow];
            if (!item && popouts.open) {
                for (const row of rows) {
                    const r = row.mapToItem(null, 0, 0).x;
                    if (p.x >= r && p.x <= r + row.width)
                        return popouts.stay();
                }
            }
            return popouts.leave();
        }
        if (!popouts.open || t.name === popouts.current) {
            pending = null;
            return popouts.show(t.name, t.item);
        }
        // Switching to another item waits for the pointer to settle on it
        popouts.stay();
        if (pending !== t) {
            pending = t;
            switchDelay.restart();
        }
    }

    Timer {
        id: switchDelay
        interval: Theme.animSwitch
        onTriggered: if (root.pending) {
            popouts.show(root.pending.name, root.pending.item);
            root.pending = null;
        }
    }

    // Opened from the keyboard on the focused monitor only
    IpcHandler {
        target: "power"
        enabled: root.screen?.name === Hyprland.focusedMonitor?.name

        function toggle(): void {
            if (popouts.current === "power") {
                popouts.close();
                return;
            }
            popouts.close();
            popouts.show("power", power);
            popouts.pinned = true;
        }
    }

    HyprlandFocusGrab {
        windows: [root]
        active: popouts.pinned
        onCleared: popouts.close()
    }

    Item {
        anchors.fill: parent

        HoverHandler {
            id: hover
            onPointChanged: root.track()
            onHoveredChanged: root.track()
        }

        Connections {
            target: popouts
            function onBusyChanged() { root.track(); }
        }

        // Toast clicks open this same popout, so they get the bar connection too
        Connections {
            target: WindowManagerService

            function onOpenNotifications(screenName: string) {
                if (root.screen?.name !== screenName)
                    return;
                popouts.pinned = false;
                popouts.show("notifications", notif);
                popouts.pinned = true;
            }
        }

        // Below the bar, so panels can slide out from behind it
        Popouts {
            id: popouts
            anchors.fill: parent
            sysMonitor: sysMonitor
        }

        Rectangle {
            id: bar

            width: parent.width
            height: Config.barHeight
            color: Config.backgroundColor

            // Background of the status group, drawn under the hover pill
            Rectangle {
                x: rightRow.x - 12
                width: rightRow.width + 24
                height: 26
                anchors.verticalCenter: parent.verticalCenter
                radius: height / 2
                color: "transparent"
            }

            // Hover background disabled: icons change color only.

            RowLayout {
                id: leftRow

                anchors {
                    left: parent.left
                    leftMargin: Config.spacing
                    verticalCenter: parent.verticalCenter
                }
                spacing: Config.spacing

                LauncherButton {
                    id: launcher
                    Layout.alignment: Qt.AlignVCenter
                }

                Workspaces {
                    id: workspaces
                    Layout.alignment: Qt.AlignVCenter
                }

                SysMonitor {
                    id: sysMonitor
                    Layout.alignment: Qt.AlignVCenter
                    popouts: root.popoutPanel
                    lit: popouts.current === "sysmonitor"
                }

                MediaWidget {
                    id: media
                    Layout.alignment: Qt.AlignVCenter
                    popouts: root.popoutPanel
                    lit: popouts.current === "media"
                }
            }
            // Centre: the clock is its own pill, lit while the calendar is open
            Clock {
                id: clock
                anchors.horizontalCenter: parent.horizontalCenter
                lit: popouts.current === "calendar"
            }

            Row {
                id: rightRow

                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 16

                Tray { id: tray }

                NetworkIcon { id: network; lit: popouts.current === "network" }
                Bluetooth { id: bluetooth; lit: popouts.current === "bluetooth" }
                Battery { id: battery; lit: popouts.current === "battery" }
                Volume { id: volume; lit: popouts.current === "volume" }
                NotificationButton {
                    id: notif
                    lit: popouts.current === "notifications"
                    popouts: root.popoutPanel
                }
                PowerButton { id: power; lit: popouts.current === "power" }
            }
        }
    }
}
