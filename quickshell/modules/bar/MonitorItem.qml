import QtQuick
import QtQuick.Layouts
import qs.config

Item {
    id: it

    required property var host
    required property string resourceKey

    readonly property string style: host.style
    readonly property color tone: host.toneFor(resourceKey)
    readonly property real progress: Math.round(host.progressFor(resourceKey) * 50) / 50
    readonly property string icon: host.info[resourceKey].icon

    implicitWidth: row.implicitWidth
    implicitHeight: Config.barIslandHeight

    TextMetrics {
        id: metrics
        font: label.font
        text: "0".repeat(it.host.reserveFor(it.resourceKey))
    }

    RowLayout {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Text {
            visible: it.style === "default" && it.host.showIcon
            text: it.icon
            color: it.tone
            font.family: Config.font
            font.pixelSize: 13
        }

        Item {
            visible: it.style === "gauge"
            Layout.preferredWidth: 24
            Layout.preferredHeight: 24

            Gauge {
                anchors.fill: parent
                value: it.progress
                color: it.tone
                thickness: 2.6
            }
            Text {
                visible: it.host.showIcon
                anchors.centerIn: parent
                text: it.icon
                color: it.tone
                font.family: Config.font
                font.pixelSize: 10
            }
        }

        ColumnLayout {
            visible: it.style === "bar"
            spacing: 3

            Text {
                visible: it.host.showIcon
                Layout.alignment: Qt.AlignHCenter
                text: it.icon
                color: it.tone
                font.family: Config.font
                font.pixelSize: 12
            }
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 22
                Layout.preferredHeight: 4
                radius: 2
                color: Qt.rgba(it.tone.r, it.tone.g, it.tone.b, 0.18)

                Rectangle {
                    width: parent.width * it.progress
                    height: parent.height
                    radius: 2
                    color: it.tone

                    Behavior on width { NumberAnimation { duration: Config.animDuration; easing.type: Easing.OutCubic } }
                }
            }
        }

        Text {
            id: label
            visible: it.host.showText
            Layout.minimumWidth: metrics.width
            text: it.host.textFor(it.resourceKey)
            color: it.host.colorizeText ? it.tone : Config.textColor
            font.family: Config.font
            font.pixelSize: 11
            font.bold: true
        }
    }
}
