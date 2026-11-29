import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
    id: root

    property alias text: input.text
    property string placeholder: "Search"
    property Item popouts: null

    function clear() { input.text = ""; }
    function focusInput() {
        if (popouts)
            popouts.pinned = true;
        Qt.callLater(() => input.forceActiveFocus());
    }

    implicitHeight: 40
    radius: 12
    color: Config.surface0Color
    border.width: 2
    border.color: input.activeFocus ? Config.accentColor : Config.surface2Color

    Behavior on border.color { ColorAnimation { duration: Config.animDurationShort } }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.IBeamCursor
        onPressed: root.focusInput()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        Text {
            text: "\uf002"
            color: Config.subtextColor
            font.family: Config.font
            font.pixelSize: 14
        }

        TextInput {
            id: input
            Layout.fillWidth: true
            color: Config.textColor
            selectionColor: Config.accentColor
            selectedTextColor: Config.textReverseColor
            font.family: Config.font
            font.pixelSize: 13
            clip: true
            activeFocusOnPress: true

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
                propagateComposedEvents: true
                onPressed: mouse => {
                    root.focusInput();
                    mouse.accepted = false;
                }
            }

            Text {
                visible: input.text === ""
                text: root.placeholder
                color: Config.mutedColor
                font: input.font
            }
        }

        Text {
            visible: input.text !== ""
            text: "\uf00d"
            color: Config.subtextColor
            font.family: Config.font
            font.pixelSize: 13

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: root.clear()
            }
        }
    }
}
