pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.config


Rectangle {
    id: root

    property int count: Config.workspaceCount
    property double lastScroll: 0

    // target is a workspace number or "e+1" / "e-1"
    function goto(target) {
        Hyprland.dispatch(`hl.dsp.focus({ workspace = "${target}" })`);
    }

    implicitWidth: row.implicitWidth + Config.padding * 2 + 4
    implicitHeight: Config.barButtonHeight
    radius: height / 2
    color: Config.surface0Color

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: Math.max(4, Math.round(Config.spacing / 2))

        Repeater {
            model: root.count

            delegate: Rectangle {
                id: ws

                required property int index
                readonly property int wsId: index + 1
                readonly property bool focused: Hyprland.focusedWorkspace?.id === wsId
                readonly property bool occupied: Hyprland.workspaces.values.some(w => w.id === wsId)

                implicitWidth: focused ? 26 : 10
                implicitHeight: 10
                Layout.preferredWidth: implicitWidth
                Layout.preferredHeight: implicitHeight
                radius: height / 2
                color: focused ? Config.accentColor
                    : occupied ? Config.textColor
                    : Config.surface2Color

                Behavior on implicitWidth {
                    NumberAnimation {
                        duration: Config.animDurationShort
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on color {
                    ColorAnimation { duration: Config.animDurationShort }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.goto(ws.wsId)
                }
            }
        }
    }

    // Throttle touchpad scroll so it doesn't fire a burst of dispatches
    WheelHandler {
        onWheel: event => {
            const now = Date.now();
            if (now - root.lastScroll < Config.workspaceScrollThrottle)
                return;
            root.lastScroll = now;
            root.goto(event.angleDelta.y > 0 ? "e-1" : "e+1");
        }
    }
}
