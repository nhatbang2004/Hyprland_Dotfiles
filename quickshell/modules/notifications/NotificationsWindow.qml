pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import "../../components/"

// One per bar; shows itself while NotificationService.historyScreen names its
// screen. Opens just under the bell, with DND and clear in the header.
PanelWindow {
    id: root

    // Passed by the bell: reading `screen` here would loop when the panel maps
    property string screenName: ""
    readonly property bool wanted: NotificationService.historyScreen !== "" && NotificationService.historyScreen === root.screenName
    readonly property int popupWidth: Config.fontSizeNormal * 26
    readonly property int popupMaxHeight: screen ? screen.height - Config.barReservedHeight - Config.spacing * 2 : 700
    readonly property int rowHeight: 62

    WlrLayershell.namespace: "qs_notifications"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.exclusiveZone: -1

    anchors {
        top: true
        right: true
    }
    margins {
        top: Config.barReservedHeight + Config.spacing
        right: Config.spacing
    }

    implicitWidth: root.popupWidth
    implicitHeight: Math.min(root.popupMaxHeight, column.implicitHeight + Config.spacing * 2)
    color: "transparent"
    visible: false

    // Delay the actual close so clicking the bell while the panel is open
    // still toggles it shut (the focus grab is cleared before the click).
    property bool closing: false
    // The surface maps instantly; its contents slide in from behind the bar.
    property real slideY: 0

    NumberAnimation {
        id: openAnim

        target: root
        property: "slideY"
        to: 0
        duration: Config.animDurationLong
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.emphasizedDecel
    }

    NumberAnimation {
        id: closeAnim

        target: root
        property: "slideY"
        duration: Config.animDurationLong
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.emphasizedAccel
    }

    function closeWindow() {
        if (!root.visible || root.closing)
            return;
        root.closing = true;
        closeAnim.to = -root.implicitHeight;
        closeAnim.start();
        closeTimer.restart();
    }

    Timer {
        id: closeTimer

        interval: Config.animDurationLong
        onTriggered: {
            root.closing = false;
            root.visible = false;
            if (NotificationService.historyScreen === root.screenName)
                NotificationService.closeHistory();
        }
    }

    onWantedChanged: {
        if (wanted) {
            closeTimer.stop();
            closeAnim.stop();
            root.closing = false;
            if (!root.visible) {
                root.slideY = -root.implicitHeight;
                root.visible = true;
            }
            openAnim.start();
            focusGrab.rearm();
        } else if (root.visible && !root.closing) {
            root.closeWindow();
        }
    }

    onVisibleChanged: {
        if (root.visible) {
            WindowManagerService.popupMapped("Notifications");
            content.forceActiveFocus();
        } else {
            WindowManagerService.popupUnmapped("Notifications");
        }
    }

    Component.onDestruction: {
        if (root.visible)
            WindowManagerService.popupUnmapped("Notifications");
    }

    Connections {
        target: WindowManagerService

        function onCloseRequested(except: string) {
            if (except !== "Notifications")
                root.closeWindow();
        }
    }

    DelayedFocusGrab {
        id: focusGrab

        windows: [root]
        wanted: root.visible && !root.closing
        onTaken: content.forceActiveFocus()
        onCleared: {
            if (root.visible && !root.closing)
                root.closeWindow();
        }
    }

    MouseArea {
        anchors.fill: parent
        transform: Translate { y: root.slideY }
        onClicked: root.closeWindow()
    }

    Rectangle {
        anchors.fill: parent
        radius: Config.radius
        color: Config.backgroundTransparentColor
        transform: Translate { y: root.slideY }
    }

    Item {
        id: content

        anchors.fill: parent
        transform: Translate { y: root.slideY }
        focus: true

        Keys.onEscapePressed: root.closeWindow()

        ColumnLayout {
            id: column

            x: Config.spacing
            y: Config.spacing
            width: root.popupWidth - Config.spacing * 2
            spacing: Config.spacing

            RowLayout {
                Layout.fillWidth: true
                spacing: Config.spacing

                Text {
                    text: NotificationService.dndEnabled ? "󱏧" : ""
                    font.family: Config.font
                    font.pixelSize: Config.fontSizeIcon
                    color: Config.accentColor
                }

                ColumnLayout {
                    spacing: 0

                    Text {
                        text: "Notifications"
                        font.family: Config.font
                        font.pixelSize: Config.fontSizeNormal
                        font.bold: true
                        color: Config.textColor
                    }

                    Text {
                        readonly property int apps: NotificationService.groupNames.length

                        text: NotificationService.dndEnabled ? "Do not disturb" : NotificationService.count + " · " + apps + (apps === 1 ? " app" : " apps")
                        font.family: Config.font
                        font.pixelSize: Config.fontSizeSmall
                        color: Config.subtextColor
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                Rectangle {
                    Layout.preferredWidth: Config.fontSizeIcon
                    Layout.preferredHeight: Config.fontSizeIcon
                    radius: Config.radius / 2
                    color: NotificationService.dndEnabled ? Config.accentColor : Config.surface1Color

                    Text {
                        anchors.centerIn: parent
                        text: ""
                        font.family: Config.font
                        font.pixelSize: Config.fontSizeSmall
                        color: NotificationService.dndEnabled ? Config.textReverseColor : Config.textColor
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: NotificationService.toggleDnd()
                    }
                }

                Rectangle {
                    visible: NotificationService.count > 0
                    Layout.preferredWidth: Config.fontSizeIcon
                    Layout.preferredHeight: Config.fontSizeIcon
                    radius: Config.radius / 2
                    color: Config.surface1Color

                    Text {
                        anchors.centerIn: parent
                        text: ""
                        font.family: Config.font
                        font.pixelSize: Config.fontSizeSmall
                        color: Config.textColor
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: NotificationService.clearAll()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: Config.surface1Color
            }

            ListView {
                id: list

                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(NotificationService.count * root.rowHeight, Math.max(0, root.popupMaxHeight - 150))
                Layout.maximumHeight: Math.max(0, root.popupMaxHeight - 150)
                clip: true
                spacing: Config.spacing / 2
                model: NotificationService.list

                delegate: Item {
                    required property var modelData

                    width: list.width
                    height: root.rowHeight

                    Rectangle {
                        id: row

                        anchors.fill: parent
                        radius: Config.radius / 2
                        color: rowMouse.containsMouse ? Config.cardHoverColor : Config.cardColor

                        NotificationIcon {
                            id: notifIcon

                            anchors {
                                left: parent.left
                                leftMargin: Config.padding
                                verticalCenter: parent.verticalCenter
                            }
                            size: Math.round(Config.notifImageSize * 0.7)
                            notif: modelData
                        }

                        Text {
                            id: appName

                            anchors {
                                top: parent.top
                                left: notifIcon.right
                                right: parent.right
                                topMargin: Config.padding
                                leftMargin: Config.spacing
                                rightMargin: Config.padding
                            }
                            text: modelData.appName
                            font.family: Config.font
                            font.pixelSize: Config.fontSizeSmall
                            font.bold: true
                            color: Config.accentColor
                            elide: Text.ElideRight
                        }

                        Text {
                            anchors {
                                top: appName.bottom
                                left: notifIcon.right
                                right: parent.right
                                leftMargin: Config.spacing
                                rightMargin: Config.padding
                            }
                            text: modelData.summary + (modelData.body ? " — " + modelData.body.replace(/<[^>]*>/g, "") : "")
                            font.family: Config.font
                            font.pixelSize: Config.fontSizeSmall
                            color: Config.textColor
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }

                        MouseArea {
                            id: rowMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: NotificationService.activate(modelData)
                        }
                    }
                }
            }

            Text {
                visible: NotificationService.count === 0
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                text: "No notifications"
                font.family: Config.font
                font.pixelSize: Config.fontSizeSmall
                color: Config.subtextColor
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
