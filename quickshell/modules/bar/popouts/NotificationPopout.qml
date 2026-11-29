pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.config
import qs.components
import qs.services
import "../../notifications"

// Notification history rendered inside the shared popout panel, so the bell
// behaves like the other bar icons: hover opens it, clicking inside pins it.
Item {
    id: root

    required property Item popouts
    property bool here: false

    readonly property int rowHeight: 56
    readonly property int maxRows: 6
    readonly property int maxHeight: Config.fontSizeNormal * 32
    readonly property int listHeight: Math.min(NotificationService.count, root.maxRows) * root.rowHeight

    implicitWidth: Config.fontSizeNormal * 26
    implicitHeight: Math.min(
        root.maxHeight,
        header.implicitHeight + Config.spacing * 3
            + (NotificationService.count > 0 ? root.listHeight : empty.implicitHeight)
            + Theme.padTop + Theme.pad
    )

    onHereChanged: if (here) NotificationService.markSeen()

    ColumnLayout {
        id: column

        anchors {
            fill: parent
            leftMargin: Theme.pad
            rightMargin: Theme.pad
            topMargin: Theme.padTop
            bottomMargin: Theme.pad
        }
        spacing: Config.spacing

        RowLayout {
            id: header

            Layout.fillWidth: true
            spacing: Config.spacing

            NerdIcon {
                text: NotificationService.dndEnabled ? "󱏧" : ""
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

                    text: NotificationService.dndEnabled ? "Do not disturb"
                        : NotificationService.count + " · " + apps + (apps === 1 ? " app" : " apps")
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

                Behavior on color {
                    ColorAnimation { duration: Config.animDuration }
                }

                NerdIcon {
                    anchors.centerIn: parent
                    text: ""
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

                NerdIcon {
                    anchors.centerIn: parent
                    text: ""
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
            Layout.preferredHeight: root.listHeight
            clip: true
            spacing: Config.spacing / 2
            model: NotificationService.list

            delegate: Item {
                required property var modelData

                width: list.width
                height: root.rowHeight

                Rectangle {
                    anchors.fill: parent
                    radius: Config.radius / 2
                    color: rowMouse.containsMouse ? Config.cardHoverColor : Config.cardColor

                    Behavior on color {
                        ColorAnimation { duration: Config.animDuration }
                    }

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
                        acceptedButtons: Qt.LeftButton | Qt.RightButton

                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton)
                                NotificationService.dismissConversation(NotificationService.conversationKey(modelData));
                            else
                                NotificationService.activate(modelData);
                        }
                    }
                }
            }
        }

        Text {
            id: empty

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
