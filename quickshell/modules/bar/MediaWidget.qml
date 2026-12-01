pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import qs.config
import qs.components
import qs.services

// Compact "Music" surface: artwork, live spectrum, scrolling metadata and
// inline transport. Left click opens the Now Playing popout; right click
// switches between the full widget and a cava-only visualizer.
Rectangle {
    id: root

    property Item popouts: null
    property bool lit: false
    readonly property bool hovered: hover.hovered
    readonly property bool cavaMode: Media.cavaMode
    readonly property bool hasPlayer: !!Media.player
    readonly property bool transportVisible: hasPlayer && !cavaMode && width >= 170
    readonly property bool levelsVisible: hasPlayer && width >= 148

    visible: Config.barShowMedia && Media.isSpotify
    implicitWidth: cavaMode ? Config.mediaCavaWidth
        : (hasPlayer ? Config.mediaWidgetWidth : Config.mediaWidgetCompactWidth)
    implicitHeight: Config.barIslandHeight
    radius: height / 2
    // The collapsed cava floats on the bar with no pill behind it.
    color: root.cavaMode ? "transparent"
        : (lit || hovered) ? Config.surface1Color : Config.surface0Color

    Behavior on color { ColorAnimation { duration: Config.animDuration } }
    Behavior on implicitWidth { NumberAnimation { duration: Config.animDurationShort; easing.type: Easing.OutCubic } }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    ClippingRectangle {
        id: cover
        visible: !root.cavaMode
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 22
        height: 22
        radius: 6
        color: Config.surface2Color

        Image {
            id: art
            anchors.fill: parent
            source: Media.artwork
            sourceSize: Qt.size(64, 64)
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            visible: status === Image.Ready
        }

        Icon {
            anchors.centerIn: parent
            visible: art.status !== Image.Ready
            text: "music_note"
            font.pixelSize: 13
            color: Config.mutedColor
        }
    }

    Row {
        id: meter
        x: root.cavaMode ? (root.width - width) / 2 : cover.x + cover.width + 7
        anchors.verticalCenter: parent.verticalCenter
        height: 16
        spacing: 1.4
        visible: root.cavaMode || root.levelsVisible

        Repeater {
            model: 8

            Rectangle {
                required property int index
                readonly property real level: Media.levels[index] || 0
                y: (meter.height - height) / 2
                width: 1.65
                radius: width / 2
                antialiasing: true
                height: 2 + 10 * level
                color: Config.accentColor
                opacity: Media.playing ? 0.85 : 0.35

                Behavior on height {
                    NumberAnimation { duration: Media.playing ? 42 : 185; easing.type: Easing.OutSine }
                }
                Behavior on opacity { NumberAnimation { duration: 120 } }
            }
        }
    }

    Marquee {
        id: ticker
        x: root.levelsVisible ? meter.x + meter.width + 9 : cover.x + cover.width + 8
        width: Math.max(0, (root.transportVisible ? transport.x - 7 : root.width - 7) - x)
        height: parent.height
        visible: !root.cavaMode && width >= 30
        fontSize: 12
        textColor: Config.textColor
        fallback: "Music"
        artist: Media.artist
        track: Media.title
        playerName: Media.player?.identity ?? ""
        active: root.visible
    }

    // Fills the non-control area; the transport buttons sit above it.
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                Media.cavaMode = !Media.cavaMode;
                return;
            }
            if (!root.popouts)
                return;
            if (root.popouts.current === "media") {
                root.popouts.close();
                return;
            }
            root.popouts.pinned = false;
            root.popouts.show("media", root);
            root.popouts.pinned = true;
        }
    }

    Row {
        id: transport
        anchors.right: parent.right
        anchors.rightMargin: 5
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height
        spacing: 0
        visible: root.transportVisible

        component MediaButton: Item {
            id: button
            required property string icon
            required property string description
            property bool actionable: true
            signal triggered()

            width: 24
            height: root.height
            opacity: actionable ? 1 : 0.38

            Icon {
                anchors.centerIn: parent
                text: button.icon
                font.pixelSize: 14
                color: button.actionable ? Config.textColor : Config.subtextColor
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        Media.cavaMode = !Media.cavaMode;
                        return;
                    }
                    if (button.actionable)
                        button.triggered();
                }
            }
        }

        MediaButton {
            icon: "skip_previous"
            description: "Previous track"
            actionable: Media.player?.canGoPrevious ?? false
            onTriggered: Media.player?.previous()
        }
        MediaButton {
            icon: Media.playing ? "pause" : "play_arrow"
            description: Media.playing ? "Pause" : "Play"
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
}
