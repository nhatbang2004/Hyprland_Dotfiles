import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.config
import qs.components
import qs.services

Item {
    id: root

    required property Item popouts
    property bool here: false

    readonly property UPowerDevice dev: UPower.displayDevice
    readonly property real frac: dev?.percentage ?? 0
    readonly property int state: dev?.state ?? UPowerDeviceState.Unknown
    readonly property bool charging: state === UPowerDeviceState.Charging
    readonly property bool full: state === UPowerDeviceState.FullyCharged || (!UPower.onBattery && frac >= 0.99)
    readonly property bool hasBattery: dev?.isLaptopBattery ?? false
    readonly property bool low: hasBattery && !charging && frac <= 0.15

    readonly property var modes: [
        { label: "Eco", glyph: "\uf06c", profile: PowerProfile.PowerSaver },
        { label: "Balanced", glyph: "\uf24e", profile: PowerProfile.Balanced },
        { label: "Performance", glyph: "", profile: PowerProfile.Performance }
    ]

    function duration(s) {
        const h = Math.floor(s / 3600), m = Math.round(s % 3600 / 60);
        return h ? `${h} h ${m} min` : `${m} min`;
    }

    readonly property string status: full ? "Fully charged"
        : charging ? (dev.timeToFull > 0 ? `Full in ${duration(dev.timeToFull)}` : "Charging")
        : !UPower.onBattery ? "Plugged in, not charging"
        : dev?.timeToEmpty > 0 ? `${duration(dev.timeToEmpty)} left`
        : "On battery"

    implicitWidth: 336
    implicitHeight: content.implicitHeight + Theme.padTop + Theme.pad

    Column {
        id: content

        x: Theme.pad
        y: Theme.padTop
        width: parent.width - Theme.pad * 2
        spacing: 12

        Text {
            visible: root.hasBattery
            text: Math.round(root.frac * 100) + "%"
            color: root.low ? Theme.urgent : Theme.text
            font.family: Theme.font
            font.pixelSize: 38
            font.weight: Font.Bold
        }

        Column {
            visible: root.hasBattery
            width: parent.width
            spacing: 2

            Label {
                text: root.status
                font.pixelSize: 13
                color: Theme.subtext
            }

            Label {
                visible: text !== ""
                text: [
                    Math.abs(root.dev?.changeRate ?? 0) > 0.1 ? Math.abs(root.dev.changeRate).toFixed(1) + " W" : "",
                    root.dev?.healthSupported ? "health " + Math.round(root.dev.healthPercentage) + "%" : ""
                ].filter(s => s).join(" · ")
                font.pixelSize: 11
                color: Theme.subtext
            }
        }

        Rectangle {
            visible: root.hasBattery
            width: parent.width
            height: 10
            radius: 5
            color: Theme.muted
            clip: true

            Rectangle {
                id: level
                width: Math.max(parent.height, parent.width * root.frac)
                clip: true
                height: parent.height
                radius: parent.radius
                color: root.low ? Theme.urgent : Theme.accent
                Behavior on width { NumberAnimation { duration: Theme.animPanel; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.emphasizedDecel } }

                Rectangle {
                    id: glint
                    visible: root.charging && root.here
                    width: 40
                    height: parent.height
                    radius: parent.radius
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "transparent" }
                        GradientStop { position: 0.5; color: Qt.alpha("white", 0.45) }
                        GradientStop { position: 1; color: "transparent" }
                    }

                    NumberAnimation on x {
                        running: glint.visible
                        loops: Animation.Infinite
                        from: -glint.width
                        to: level.width
                        duration: 1600
                        easing.type: Easing.InOutSine
                    }
                }
            }
        }

        Text {
            visible: Brightness.available
            text: "BRIGHTNESS"
            color: Theme.subtext
            font.family: Theme.font
            font.pixelSize: 10
            font.weight: Font.Bold
            font.letterSpacing: 1
            topPadding: 4
        }

        Rectangle {
            visible: Brightness.available
            width: parent.width
            implicitHeight: 58
            radius: Theme.radius
            color: Theme.surface

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 16
                spacing: 12

                Rectangle {
                    implicitWidth: 34
                    implicitHeight: 34
                    radius: 17
                    color: Theme.bg

                    Icon {
                        anchors.centerIn: parent
                        text: "󰃠"
                        font.pixelSize: 18
                        fill: 0
                        color: Theme.text
                    }
                }

                Slider {
                    Layout.fillWidth: true
                    value: Brightness.level
                    onMoved: v => Brightness.setLevel(v)
                    onPressedChanged: if (root.here) root.popouts.busy = pressed
                }

                Label {
                    text: Math.round(Brightness.level * 100) + "%"
                    font.pixelSize: 11
                    color: Theme.subtext
                    Layout.minimumWidth: 34
                    horizontalAlignment: Text.AlignRight
                }
            }
        }

        Text {
            text: "POWER MODE"
            color: Theme.subtext
            font.family: Theme.font
            font.pixelSize: 10
            font.weight: Font.Bold
            font.letterSpacing: 1
            topPadding: 4
        }

        Rectangle {
            width: parent.width
            implicitHeight: 86
            radius: Theme.radius
            color: Theme.surface

            RowLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 8

                Repeater {
                    model: root.modes

                    delegate: Rectangle {
                        id: btn
                        required property var modelData
                        readonly property bool selected: PowerProfiles.profile === modelData.profile
                        readonly property bool disabled: modelData.profile === PowerProfile.Performance && !PowerProfiles.hasPerformanceProfile

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Theme.radius - 2
                        opacity: disabled ? 0.4 : 1
                        color: selected ? Theme.text : hov.containsMouse ? Qt.alpha(Theme.muted, 0.35) : Theme.bg
                        Behavior on color { ColorAnimation { duration: Theme.anim } }

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: btn.modelData.glyph
                                color: btn.selected ? Theme.bg : Theme.text
                                font.family: Theme.font
                                font.pixelSize: 15
                            }

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: btn.modelData.label
                                font.pixelSize: 12
                                font.weight: Font.Bold
                                color: btn.selected ? Theme.bg : Theme.text
                            }
                        }

                        MouseArea {
                            id: hov
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: btn.disabled ? Qt.ArrowCursor : Qt.PointingHandCursor
                            onClicked: {
                                if (!btn.disabled)
                                    PowerProfiles.profile = btn.modelData.profile;
                            }
                        }
                    }
                }
            }
        }
    }
}
