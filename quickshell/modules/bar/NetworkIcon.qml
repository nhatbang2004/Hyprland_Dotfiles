import QtQuick
import qs.config
import qs.components
import qs.services

Item {
    id: root

    property bool lit: false
    property var popouts: null
    readonly property bool hovered: hover.hovered

    readonly property var levels: ["\u{f092f}", "\u{f091f}", "\u{f0922}", "\u{f0925}", "\u{f0928}"]

    anchors.verticalCenter: parent.verticalCenter
    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }

    NerdIcon {
        id: icon

        anchors.centerIn: parent
        font.pixelSize: Config.barIconSize
        text: Net.ethernet ? ""
            : !Net.wifiOn || !Net.active ? "󰤮"
            : root.levels[Math.max(0, Math.min(4, Math.floor(Net.active.signalStrength * 5)))]
        color: (root.lit || root.hovered) ? Config.accentColor : Config.textColor
        Behavior on color { ColorAnimation { duration: Config.animDuration } }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.popouts) root.popouts.toggle("network", root)
    }
}
