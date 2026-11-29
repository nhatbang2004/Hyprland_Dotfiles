pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services

// One toast in the top-right stack. Slides in on creation, pauses its timeout
// while hovered and slides out before going back to the bell's history.
Item {
    id: root

    required property var modelData
    readonly property var notif: modelData
    readonly property color tint: notif.isCritical ? Config.errorColor : Config.accentColor
    readonly property bool hovered: hover.hovered

    property real slide: 1
    property bool entered: false

    Component.onCompleted: {
        slide = 0;
        entered = true;
    }

    function plain(text: string): string {
        return text.replace(/<[^>]*>/g, "");
    }

    implicitWidth: Config.notifWidth
    // Collapses so the cards below move smoothly while it leaves
    implicitHeight: entered && !notif.exiting ? card.height + Config.notifSpacing : 0
    clip: height < card.height + Config.notifSpacing

    Behavior on implicitHeight {
        NumberAnimation {
            duration: Config.animDuration
            easing.type: Easing.OutQuad
        }
    }

    states: State {
        when: root.notif.exiting

        PropertyChanges {
            target: root
            slide: 1
        }
    }

    Behavior on slide {
        NumberAnimation {
            duration: Config.animHover
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.notif.exiting ? Theme.emphasizedAccel : Theme.emphasizedDecel
        }
    }

    Binding {
        target: root.notif
        property: "held"
        value: hover.hovered
    }

    Rectangle {
        id: card

        width: parent.width
        height: content.implicitHeight + Config.padding * 3
        radius: Config.radius
        color: root.hovered ? Config.cardHoverColor : Config.backgroundTransparentColor
        border.width: 1
        border.color: root.notif.isCritical ? Config.errorColor
            : root.hovered ? Qt.alpha(Config.accentColor, 0.8) : "transparent"
        opacity: 1 - root.slide
        scale: root.hovered ? 1.02 : 1
        y: root.hovered ? -2 : 0

        Behavior on color {
            ColorAnimation { duration: Config.animDuration }
        }

        Behavior on border.color {
            ColorAnimation { duration: Config.animDuration }
        }

        Behavior on scale {
            NumberAnimation {
                duration: Config.animHover
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.emphasizedDecel
            }
        }

        Behavior on y {
            NumberAnimation {
                duration: Config.animHover
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.emphasizedDecel
            }
        }

        transform: Translate {
            x: root.slide * card.width
        }

        HoverHandler {
            id: hover
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            cursorShape: Qt.PointingHandCursor

            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton) {
                    const screen = root.QsWindow.window?.screen?.name ?? "";
                    WindowManagerService.openAfterClose("Notifications", () => WindowManagerService.requestNotifications(screen), 0);
                } else {
                    NotificationService.dismissConversation(NotificationService.conversationKey(root.notif));
                }
                root.notif.hidePopup();
            }
        }

        RowLayout {
            id: content

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: Config.padding * 2
            }
            spacing: Config.spacing + Config.padding

            NotificationIcon {
                Layout.alignment: Qt.AlignTop
                notif: root.notif
            }

            Column {
                Layout.fillWidth: true
                spacing: Config.spacing / 2

                Text {
                    width: parent.width
                    text: root.plain(root.notif.appName)
                    font.family: Config.font
                    font.pixelSize: Config.fontSizeSmall
                    font.bold: true
                    color: root.tint
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }

                Text {
                    width: parent.width
                    text: root.plain(root.notif.summary)
                    font.family: Config.font
                    font.pixelSize: Config.fontSizeNormal
                    font.bold: true
                    color: Config.textColor
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }

                Text {
                    visible: text !== ""
                    width: parent.width
                    text: root.plain(root.notif.body)
                    font.family: Config.font
                    font.pixelSize: Config.fontSizeSmall
                    color: Config.subtextColor
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }
            }
        }

        // Time left before the toast goes back to the history
        Rectangle {
            visible: root.notif.timeout > 0
            anchors {
                left: parent.left
                bottom: parent.bottom
            }
            width: parent.width * root.notif.timeLeft
            height: 2
            color: root.hovered ? root.tint : Qt.alpha(root.tint, 0.8)

            Behavior on color {
                ColorAnimation { duration: Config.animDuration }
            }
        }
    }
}
