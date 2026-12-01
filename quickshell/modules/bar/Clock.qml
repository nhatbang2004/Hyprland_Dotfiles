import QtQuick
import Quickshell
import qs.config
import qs.components

// The bar's centre: a clock pill, with a soft state layer on hover.
Rectangle {
    id: root

    property bool lit: false
    property var popouts: null

    anchors.verticalCenter: parent.verticalCenter
    implicitWidth: row.implicitWidth + 28
    implicitHeight: 30
    radius: height / 2
    color: Config.backgroundColor

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: "transparent"
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: Config.barIconSize
            text: "calendar_month"
            color: (root.lit || hover.hovered) ? Config.accentColor : Config.textColor
            Behavior on color { ColorAnimation { duration: Config.animDuration } }
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.pixelSize: Config.fontSizeNormal
            font.weight: Font.Bold
            color: (root.lit || hover.hovered) ? Config.accentColor : Config.textColor
            Behavior on color { ColorAnimation { duration: Config.animDuration } }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.popouts) root.popouts.toggle("calendar", root)
    }
}
