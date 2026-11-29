pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.config
import qs.services

// Arch Linux glyph at the very right edge of the bar. Clicking it runs the
// same action as the app_launcher global shortcut.
Item {
    id: root

    readonly property bool hovered: mouse.containsMouse
    readonly property bool active: LauncherService.visible

    implicitWidth: glyph.implicitWidth + Config.padding * 2
    implicitHeight: Config.barButtonHeight

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: "transparent"
    }

    Text {
        id: glyph

        anchors.centerIn: parent
        // nf-linux-archlinux from JetBrainsMono Nerd Font.
        text: "\uf303"
        font.family: Config.font
        font.pixelSize: Config.fontSizeNormal
        color: (root.active || root.hovered) ? Config.accentColor : Config.textColor

        Behavior on color {
            ColorAnimation {
                duration: Config.animDuration
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: WindowManagerService.openAfterClose("Launcher", () => LauncherService.toggle(), 0)
    }
}
