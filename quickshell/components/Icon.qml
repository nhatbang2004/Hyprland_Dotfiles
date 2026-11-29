import QtQuick
import qs.config
import qs.services

// A Material icon name resolved to a Nerd Font glyph.
// Keeps the `text: "wifi"` API of the widgets ported from quickshell-dots.
Item {
    id: root

    property string text
    property real fill: 1
    property int weight: 600
    property alias color: label.color
    property alias font: label.font

    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight

    Text {
        id: label

        anchors.centerIn: parent
        text: Icons.glyph(root.text)
        font.family: Config.font
        font.pixelSize: Config.fontSizeIcon
        color: Config.textColor
        verticalAlignment: Text.AlignVCenter
    }
}
