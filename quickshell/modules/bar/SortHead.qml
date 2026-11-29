import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
    id: root

    property string label: ""
    property bool active: false
    property bool desc: true

    signal clicked

    implicitWidth: content.implicitWidth + 24
    implicitHeight: 30
    radius: 9
    color: active || hover.containsMouse ? Config.surface1Color : "transparent"

    Behavior on color { ColorAnimation { duration: Config.animDurationShort } }

    RowLayout {
        id: content
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: root.label
            color: root.active ? Config.accentColor : Config.subtextColor
            font.family: Config.font
            font.pixelSize: 11
            font.bold: root.active
        }
        Text {
            visible: root.active
            text: root.desc ? "\uf063" : "\uf062"
            color: Config.accentColor
            font.family: Config.font
            font.pixelSize: 9
        }
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
