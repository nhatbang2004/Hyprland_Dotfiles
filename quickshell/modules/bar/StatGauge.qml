import QtQuick
import QtQuick.Layouts
import qs.config

Item {
    id: root

    property real value: 0                       // 0..1
    property color tone: Config.accentColor
    property string big: ""
    property string label: ""
    property string sub: ""

    implicitWidth: 88
    implicitHeight: 88

    Gauge {
        anchors.fill: parent
        value: Math.round(root.value * 50) / 50
        color: root.tone
        thickness: 5
        full: true
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 0

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.big
            color: Config.textColor
            font.family: Config.font
            font.pixelSize: 15
            font.bold: true
        }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.label
            color: Config.subtextColor
            font.family: Config.font
            font.pixelSize: 10
            font.bold: true
        }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.sub
            color: Config.subtextColor
            font.family: Config.font
            font.pixelSize: 9
        }
    }
}
