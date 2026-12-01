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

    readonly property Item popoutPanel: popouts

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
                popouts: root.popoutPanel
                lit: popouts.current === "calendar"
            }

            Row {
                id: rightRow

                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 16

                Tray { id: tray }

                NetworkIcon { id: network; popouts: root.popoutPanel; lit: popouts.current === "network" }
                Bluetooth { id: bluetooth; popouts: root.popoutPanel; lit: popouts.current === "bluetooth" }
                Battery { id: battery; popouts: root.popoutPanel; lit: popouts.current === "battery" }
                Volume { id: volume; popouts: root.popoutPanel; lit: popouts.current === "volume" }
                NotificationButton {
                    id: notif
                    lit: popouts.current === "notifications"
                    popouts: root.popoutPanel
                }
                PowerButton { id: power; popouts: root.popoutPanel; lit: popouts.current === "power" }
            }
        }
    }
}
