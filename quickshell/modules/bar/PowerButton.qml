import QtQuick
import qs.config
import qs.components

Item {
    id: root

    property bool lit: false
    property var popouts: null
    readonly property bool hovered: hover.hovered

    anchors.verticalCenter: parent.verticalCenter
    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }

    NerdIcon {
        id: icon

        anchors.centerIn: parent
        text: "\u{f0425}"
        font.pixelSize: Config.barIconSize
        color: (root.lit || root.hovered) ? Config.accentColor : Config.textColor
        scale: parent.lit ? 1.12 : 1
        Behavior on color { ColorAnimation { duration: Config.animDuration } }
        Behavior on scale { NumberAnimation { duration: Config.animDurationLong; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.popouts) root.popouts.toggle("power", root)
    }
}
