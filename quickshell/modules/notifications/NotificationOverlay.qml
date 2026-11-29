pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.config
import qs.services

// Toast stack at the top right of the focused monitor, just below the bar.
// DND is handled in NotificationService: it simply never adds a popup there.
PanelWindow {
    id: root

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]

    // Keep the surface mapped even when empty. If it maps together with its
    // first card, the card is already in place on the first frame and the
    // slide-in animation is skipped.
    visible: true

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs_notifications_popup"
    WlrLayershell.exclusiveZone: -1
    // Toasts never steal focus from the window the user is working in
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: true
        right: true
    }
    margins {
        top: Config.barReservedHeight + Config.spacing
        right: Config.spacing
    }

    implicitWidth: Config.notifWidth + Config.spacing
    implicitHeight: screen ? screen.height - Config.barReservedHeight - Config.spacing * 2 : 0
    color: "transparent"

    // Only the cards take input; the rest of the column clicks through
    mask: Region {
        item: list.contentItem
    }

    ListView {
        id: list

        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
        }
        height: Math.min(contentHeight, parent.height)
        interactive: false

        model: ScriptModel {
            values: [...NotificationService.popups]
        }

        delegate: NotificationPopup {
            width: list.width
        }

        // NotificationPopup owns its own slide-in/out through `slide`, so no
        // add/remove transition here (that would slide twice). Only smooth
        // the cards that shift when one enters or leaves the stack.
        displaced: Transition {
            NumberAnimation {
                property: "y"
                duration: Config.animDuration
                easing.type: Easing.OutCubic
            }
        }
    }
}
