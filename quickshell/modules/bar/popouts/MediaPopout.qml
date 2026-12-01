pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import qs.config
import qs.components
import qs.services

// Now Playing panel rendered inside the shared bar Popouts panel.
Item {
    id: root

    required property Item popouts
    property bool here: false

    readonly property real duration: Math.max(0, Media.duration)
    readonly property real progress: duration > 0 ? Math.max(0, Math.min(1, position / duration)) : 0
    property real position: 0

    function updatePosition() { position = Math.max(0, Media.readPosition()) }
    function clock(value) {
        if (!Number.isFinite(value) || value < 0)
            return "0:00";
        const seconds = Math.floor(value);
        return Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0");
    }

    onHereChanged: if (here) updatePosition()
    Timer {
        interval: 250
        repeat: true
        running: root.here && !!Media.player
        onTriggered: root.updatePosition()
    }

    implicitWidth: Config.mediaPanelWidth
    implicitHeight: 360
    width: implicitWidth
    height: implicitHeight

    Row {
        x: 20
        y: 14
        height: 28
        spacing: 9

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            text: "music_note"
            font.pixelSize: 20
            color: Config.accentColor
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: "Now Playing"
            font.pixelSize: 18
            font.weight: Font.DemiBold
        }
    }

    Label {
        anchors.right: parent.right
        anchors.rightMargin: 20
        y: 18
        height: 24
        width: 200
        text: Media.player?.identity || "No player"
        color: Config.subtextColor
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        font.pixelSize: 11
    }

    ClippingRectangle {
        id: artwork
        x: 20
        y: 52
        width: 168
        height: 168
        radius: 20
        color: Config.surface0Color

        Image {
            id: cover
            anchors.fill: parent
            source: Media.artwork
            sourceSize: Qt.size(336, 336)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        Icon {
            anchors.centerIn: parent
            visible: cover.status !== Image.Ready
            text: "music_note"
            font.pixelSize: 48
            color: Config.mutedColor
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 44
            color: "#66000000"

            Row {
                id: spectrum
                anchors.centerIn: parent
                height: 22
                spacing: 3

                Repeater {
                    model: 12

                    Rectangle {
                        required property int index
                        y: (spectrum.height - height) / 2
                        width: 3
                        radius: 1.5
                        height: 3 + 18 * (Media.levels[index % Math.max(1, Media.levels.length)] || 0)
                        color: Config.accentColor
                        opacity: Media.playing ? 0.9 : 0.42

                        Behavior on height {
                            NumberAnimation { duration: Media.playing ? 46 : 170; easing.type: Easing.OutSine }
                        }
                    }
                }
            }
        }
    }

    Item {
        x: 206
        y: 52
        width: root.width - x - 20
        height: 168

        Label {
            width: parent.width
            height: 26
            text: Media.title || "Nothing playing"
            font.pixelSize: 17
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Label {
            y: 26
            width: parent.width
            height: 20
            text: Media.artist || "Start playback to see media here"
            color: Config.subtextColor
            font.pixelSize: 12
            elide: Text.ElideRight
        }
        Label {
            y: 46
            width: parent.width
            height: 18
            visible: !!Media.album
            text: Media.album
            color: Config.subtextColor
            font.pixelSize: 10
            elide: Text.ElideRight
        }

        Rectangle {
            y: 68
            width: parent.width
            height: parent.height - y
            radius: 14
            color: Config.surface0Color

            Rectangle {
                x: 12
                y: 14
                width: 3
                height: parent.height - 28
                radius: 1.5
                color: Config.accentColor
            }

            Marquee {
                x: 24
                y: 10
                width: parent.width - 36
                height: parent.height - 20
                artist: Media.artist
                track: Media.title
                playerName: Media.player?.identity ?? ""
                fallback: "No lyrics available"
                active: root.here
                lyricRows: true
                fontSize: 12
                textColor: Config.textColor
            }
        }
    }

    Item {
        id: progressRow
        x: 20
        y: 236
        width: parent.width - 40
        height: 34

        Rectangle {
            x: 0
            y: 6
            width: parent.width
            height: 6
            radius: 3
            color: Config.surface1Color
        }
        Rectangle {
            x: 0
            y: 6
            width: parent.width * root.progress
            height: 6
            radius: 3
            color: Config.accentColor

            Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.Linear } }
        }
        Rectangle {
            x: Math.max(0, Math.min(parent.width - width, parent.width * root.progress - width / 2))
            y: 3
            width: 12
            height: 12
            radius: 6
            color: Config.accentColor

            Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.Linear } }
        }
        Label {
            y: 17
            width: 80
            height: 17
            text: root.clock(root.position)
            color: Config.subtextColor
            font.pixelSize: 10
        }
        Label {
            y: 17
            anchors.right: parent.right
            width: 80
            height: 17
            text: root.clock(root.duration)
            color: Config.subtextColor
            horizontalAlignment: Text.AlignRight
            font.pixelSize: 10
        }
    }

    Row {
        id: controls
        anchors.horizontalCenter: parent.horizontalCenter
        y: 278
        height: 50
        spacing: 12

        MediaButton {
            icon: "skip_previous"
            description: "Previous track"
            actionable: Media.player?.canGoPrevious ?? false
            onTriggered: Media.player?.previous()
        }
        MediaButton {
            icon: Media.playing ? "pause" : "play_arrow"
            description: Media.playing ? "Pause" : "Play"
            primary: true
            actionable: Media.player?.canTogglePlaying ?? false
            onTriggered: Media.player?.togglePlaying()
        }
        MediaButton {
            icon: "skip_next"
            description: "Next track"
            actionable: Media.player?.canGoNext ?? false
            onTriggered: Media.player?.next()
        }
    }

    component MediaButton: Rectangle {
        id: button
        required property string icon
        required property string description
        property bool primary: false
        property bool actionable: true
        signal triggered()

        width: primary ? 54 : 46
        height: primary ? 48 : 42
        anchors.verticalCenter: parent.verticalCenter
        radius: primary ? 16 : 14
        color: primary ? Config.accentColor
            : (buttonHit.containsMouse ? Config.surface1Color : Config.surface0Color)
        opacity: actionable ? 1 : 0.38
        scale: buttonHit.pressed ? 0.95 : 1

        Behavior on color { ColorAnimation { duration: Config.animDurationShort } }
        Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

        Icon {
            anchors.centerIn: parent
            text: button.icon
            font.pixelSize: button.primary ? 22 : 18
            color: button.primary ? Config.textReverseColor : Config.textColor
        }

        MouseArea {
            id: buttonHit
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            enabled: button.actionable
            onClicked: button.triggered()
        }
    }
}
