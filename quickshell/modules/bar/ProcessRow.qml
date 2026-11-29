import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
    id: root

    required property var table
    required property string pid
    required property string name
    required property real cpu
    required property real rss              // KiB

    property bool expanded: false
    property string user: ""
    property string cmd: ""

    signal toggled
    signal terminate

    function tint(c, a) { return Qt.rgba(c.r, c.g, c.b, a); }
    function memText(kib) {
        return kib >= 1048576 ? (kib / 1048576).toFixed(1) + " GB" : (kib / 1024).toFixed(1) + " MB";
    }
    function memTone(kib) {
        const gb = kib / 1048576;
        return gb >= 2.5 ? Config.errorColor : gb >= 1 ? Config.warningColor : Config.textColor;
    }
    function cpuTone(v) {
        return v >= 80 ? Config.errorColor : v >= 50 ? Config.warningColor : Config.textColor;
    }

    width: ListView.view.width
    height: 46 + (expanded ? detail.implicitHeight + 12 : 0)
    radius: 12
    color: expanded ? Config.surface1Color : hover.containsMouse ? tint(Config.textColor, 0.05) : "transparent"

    Behavior on color { ColorAnimation { duration: Config.animDurationShort } }
    Behavior on height { NumberAnimation { duration: Config.animDuration; easing.type: Easing.OutCubic } }

    RowLayout {
        id: top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 8
        anchors.rightMargin: 4
        height: 46
        spacing: 0

        Text {
            Layout.preferredWidth: 28
            text: "\uf2db"
            color: Config.mutedColor
            font.family: Config.font
            font.pixelSize: 13
        }
        Text {
            Layout.fillWidth: true
            text: root.name
            elide: Text.ElideRight
            color: Config.textColor
            font.family: Config.font
            font.pixelSize: 12
        }

        // CPU
        Item {
            Layout.preferredWidth: root.table.colCpu
            Layout.preferredHeight: 28

            Rectangle {
                anchors.centerIn: parent
                width: 70
                height: 28
                radius: 8
                color: root.cpu >= 50 ? root.tint(root.cpuTone(root.cpu), 0.16) : Config.surface2Color

                Text {
                    anchors.centerIn: parent
                    text: root.cpu.toFixed(1) + "%"
                    color: root.cpuTone(root.cpu)
                    font.family: Config.font
                    font.pixelSize: 11
                    font.bold: true
                }
            }
        }

        Item {
            Layout.preferredWidth: root.table.colMem
            Layout.preferredHeight: 28

            Rectangle {
                anchors.centerIn: parent
                width: 84
                height: 28
                radius: 8
                color: root.rss >= 1048576 ? root.tint(root.memTone(root.rss), 0.16) : Config.surface2Color

                Text {
                    anchors.centerIn: parent
                    text: root.memText(root.rss)
                    color: root.memTone(root.rss)
                    font.family: Config.font
                    font.pixelSize: 11
                    font.bold: true
                }
            }
        }

        // PID
        Text {
            Layout.preferredWidth: root.table.colPid
            horizontalAlignment: Text.AlignHCenter
            text: root.pid
            color: Config.subtextColor
            font.family: Config.font
            font.pixelSize: 11
        }

        Text {
            Layout.preferredWidth: root.table.colChev
            horizontalAlignment: Text.AlignHCenter
            text: root.expanded ? "\uf077" : "\uf078"
            color: Config.mutedColor
            font.family: Config.font
            font.pixelSize: 10
        }
    }

    MouseArea {
        id: hover
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 46
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }

    ColumnLayout {
        id: detail
        visible: root.expanded
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: top.bottom
        anchors.leftMargin: 36
        anchors.rightMargin: 14
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "User"
                color: Config.subtextColor
                font.family: Config.font
                font.pixelSize: 11
            }
            Text {
                text: root.user || "…"
                color: Config.textColor
                font.family: Config.font
                font.pixelSize: 11
                font.bold: true
            }
            Item { Layout.fillWidth: true }

            Rectangle {
                implicitWidth: killLabel.implicitWidth + 24
                implicitHeight: 26
                radius: 8
                color: root.tint(Config.errorColor, kill.containsMouse ? 0.28 : 0.16)

                Text {
                    id: killLabel
                    anchors.centerIn: parent
                    text: "Terminate"
                    color: Config.errorColor
                    font.family: Config.font
                    font.pixelSize: 11
                    font.bold: true
                }
                MouseArea {
                    id: kill
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.terminate()
                }
            }
        }
        Text {
            Layout.fillWidth: true
            text: root.cmd
            wrapMode: Text.WrapAnywhere
            maximumLineCount: 3
            elide: Text.ElideRight
            color: Config.subtextColor
            font.family: Config.font
            font.pixelSize: 10
        }
    }
}
