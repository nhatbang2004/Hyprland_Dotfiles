pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.config
import qs.components
import qs.services
import "../notifications/"

// The bell: a badge counting the conversations not seen yet. Left click
// opens the history, right click toggles do not disturb, middle click clears
// everything.
Item {
    id: root

    readonly property string screenName: QsWindow.window?.screen?.name ?? ""
    readonly property int unseen: NotificationService.unseenCount
    readonly property bool active: NotificationService.historyScreen !== "" && NotificationService.historyScreen === screenName
    readonly property bool hovered: mouse.containsMouse

    property Item popouts: null
    property bool lit: false

    visible: Config.barShowNotifications
    implicitWidth: bell.implicitWidth//+ Config.padding * 2
    implicitHeight: Config.barButtonHeight

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: "transparent"
    }

    NerdIcon {
        id: bell

        anchors.centerIn: parent
        text: NotificationService.dndEnabled ? "\u{f009b}" : ""
        font.pixelSize: Config.barIconSize
        color: (root.active || root.lit || root.hovered) ? Config.accentColor : Config.textColor

        Behavior on color {
            ColorAnimation {
                duration: Config.animDuration
            }
        }

        // Red badge on the bell's top-right corner, without taking layout
        // space. Dimmer under do not disturb.
        Rectangle {
            readonly property int textSize: Math.round(Config.fontSizeSmall * 0.7)

            visible: root.unseen > 0
            anchors.horizontalCenter: parent.right
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: Math.round(Config.padding / 2)
            height: textSize + Math.round(Config.padding * 2 / 3)
            width: Math.max(height, badgeText.implicitWidth + Config.padding)
            radius: height / 2
            color: NotificationService.dndEnabled ? Config.surface2Color : Config.errorColor

            Text {
                id: badgeText

                anchors.centerIn: parent
                text: root.unseen > 99 ? "99+" : root.unseen
                font.family: Config.font
                font.pixelSize: parent.textSize
                font.bold: true
                color: Config.textColor
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                NotificationService.toggleDnd();
            else if (mouse.button === Qt.MiddleButton)
                NotificationService.clearAll();
            else if (popouts) {
                popouts.pinned = false;
                popouts.show("notifications", root);
                popouts.pinned = true;
            }
        }
    }

    NotificationsWindow {
        screen: root.QsWindow.window?.screen ?? null
        screenName: root.screenName
    }
}
