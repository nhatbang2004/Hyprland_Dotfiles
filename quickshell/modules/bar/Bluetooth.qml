import QtQuick
import Quickshell.Bluetooth
import qs.config
import qs.components

Item {
    id: root

    property bool lit: false
    property var popouts: null
    readonly property bool hovered: hover.hovered

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter

    anchors.verticalCenter: parent.verticalCenter
    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }

    Icon {
        id: icon

        anchors.centerIn: parent
        font.pixelSize: Config.barIconSize
        text: !root.adapter?.enabled ? "bluetooth_disabled"
            : Bluetooth.devices.values.some(d => d.connected) ? "bluetooth_connected"
            : "bluetooth"
        color: (root.lit || root.hovered) ? Config.accentColor : Config.textColor
        Behavior on color { ColorAnimation { duration: Config.animDuration } }
    }

    // Opens the panel only; it never changes the adapter's power state.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.popouts) root.popouts.toggle("bluetooth", root)
    }
}
