import QtQuick
import Quickshell.Services.Pipewire
import qs.config
import qs.components

Item {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool hovered: hover.hovered
    property bool lit: false
    property var popouts: null

    anchors.verticalCenter: parent.verticalCenter
    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    PwObjectTracker {
        objects: [root.sink]
    }

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }

    Icon {
        id: icon

        anchors.centerIn: parent
        font.pixelSize: Config.barIconSize
        text: root.muted ? "volume_mute"
            : root.volume >= 0.5 ? "volume_up"
            : root.volume > 0 ? "volume_down"
            : "no_sound"
        color: (root.lit || root.hovered) ? Config.accentColor : Config.textColor
        Behavior on color { ColorAnimation { duration: Config.animDuration } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                if (root.sink) root.sink.audio.muted = !root.muted;
                return;
            }
            if (root.popouts) root.popouts.toggle("volume", root);
        }
        onWheel: wheel => {
            if (!root.sink) return;
            const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
            root.sink.audio.volume = Math.max(0, Math.min(1, root.volume + step));
        }
    }
}
