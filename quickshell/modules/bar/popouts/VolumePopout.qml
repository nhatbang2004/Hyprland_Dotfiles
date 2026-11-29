pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.config
import qs.components
import qs.services

Item {
    id: root

    required property Item popouts
    property bool here: false
    property bool outOpen: false
    property bool inOpen: false

    readonly property var outNode: Pipewire.defaultAudioSink
    readonly property var inNode: Pipewire.defaultAudioSource
    readonly property var allNodes: Pipewire.nodes.values.filter(n => n.audio)
    readonly property var sinks: allNodes.filter(n => !n.isStream && n.isSink)
    readonly property var sources: allNodes.filter(n => !n.isStream && !n.isSink)
    readonly property var apps: allNodes.filter(n => n.isStream && isPlayback(n))
    readonly property int appsMaxHeight: 230

    function isPlayback(n) {
        const c = n.properties ? n.properties["media.class"] : undefined;
        if (c)
            return c === "Stream/Output/Audio";
        return !n.isSink;
    }
    function nodeLabel(n) {
        return n ? (n.description || n.nickname || n.name) : "—";
    }
    function appName(n) {
        const p = n.properties ?? {};
        return p["application.name"] || n.nickname || n.name;
    }
    function mediaName(n) {
        const m = (n.properties ?? {})["media.name"] ?? "";
        return m === "(null)" ? "" : m;
    }

    onHereChanged: {
        if (!here) {
            outOpen = false;
            inOpen = false;
        }
    }

    implicitWidth: 400
    implicitHeight: col.implicitHeight + Theme.padTop + Theme.pad

    PwObjectTracker { objects: root.allNodes }

    Binding {
        target: OsdGate
        property: "volumePanel"
        value: true
        when: root.here
    }

    component SectionLabel: Text {
        Layout.leftMargin: 4
        Layout.topMargin: 4
        color: Theme.subtext
        font.family: Theme.font
        font.pixelSize: 10
        font.weight: Font.Bold
        font.letterSpacing: 1
    }

    component Card: Rectangle {
        radius: Theme.radius
        color: Theme.surface
    }

    component Selector: Rectangle {
        id: sel
        property string label: ""
        property bool open: false
        signal clicked

        Layout.fillWidth: true
        implicitHeight: 38
        radius: 19
        color: sa.containsMouse ? Qt.alpha(Theme.muted, 0.45) : Theme.bg
        Behavior on color { ColorAnimation { duration: Theme.anim } }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 8

            Label {
                Layout.fillWidth: true
                text: sel.label
                elide: Text.ElideRight
                font.pixelSize: 12
                color: Theme.text
            }
            Text {
                text: sel.open ? "\uf077" : "\uf078"
                color: Theme.subtext
                font.family: Theme.font
                font.pixelSize: 9
            }
        }

        MouseArea {
            id: sa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: sel.clicked()
        }
    }

    component DeviceMenu: Rectangle {
        id: dm
        property var model: []
        property var current: null
        property Item host
        property Item anchorItem
        signal picked(var node)

        function reposition() {
            if (!host || !anchorItem)
                return;
            const p = host.mapFromItem(anchorItem, 0, 0);
            const below = p.y + anchorItem.height + 4;
            x = p.x;
            width = anchorItem.width;
            y = below + height > host.height - 8 ? Math.max(8, p.y - 4 - height) : below;
        }

        onVisibleChanged: if (visible) reposition()
        onHeightChanged: if (visible) reposition()

        z: 50
        height: Math.min(180, list.implicitHeight) + 12
        radius: Theme.radius
        color: Theme.surface
        border.color: Theme.muted
        border.width: 1

        Flickable {
            anchors.fill: parent
            anchors.margins: 6
            contentHeight: list.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: list
                width: parent.width
                spacing: 2

                Repeater {
                    model: dm.model
                    delegate: Rectangle {
                        id: dr
                        required property var modelData
                        readonly property bool isCurrent: modelData === dm.current

                        Layout.fillWidth: true
                        implicitHeight: 32
                        radius: Theme.radius - 4
                        color: da.containsMouse ? Qt.alpha(Theme.muted, 0.35) : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10

                            Label {
                                Layout.fillWidth: true
                                text: root.nodeLabel(dr.modelData)
                                elide: Text.ElideRight
                                font.pixelSize: 12
                                font.weight: dr.isCurrent ? Font.Bold : Font.Normal
                                color: dr.isCurrent ? Theme.accent : Theme.text
                            }
                            Text {
                                visible: dr.isCurrent
                                text: "\uf00c"
                                color: Theme.accent
                                font.family: Theme.font
                                font.pixelSize: 11
                            }
                        }

                        MouseArea {
                            id: da
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: dm.picked(dr.modelData)
                        }
                    }
                }
            }
        }
    }

    component VolRow: RowLayout {
        id: vr
        property var node
        property string glyph: "\uf028"
        property string mutedGlyph: "\uf026"
        readonly property bool muted: node?.audio?.muted ?? false
        readonly property real vol: node?.audio?.volume ?? 0

        Layout.fillWidth: true
        spacing: 12

        Rectangle {
            implicitWidth: 34
            implicitHeight: 34
            radius: 17
            color: mb.containsMouse ? Qt.alpha(Theme.muted, 0.45) : Theme.bg
            Behavior on color { ColorAnimation { duration: Theme.anim } }

            Text {
                anchors.centerIn: parent
                text: vr.muted ? vr.mutedGlyph : vr.glyph
                color: vr.muted ? Theme.subtext : Theme.text
                font.family: Theme.font
                font.pixelSize: 13
            }

            MouseArea {
                id: mb
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (vr.node?.audio) vr.node.audio.muted = !vr.muted
            }
        }

        Slider {
            Layout.fillWidth: true
            value: vr.vol
            dim: vr.muted
            onMoved: v => {
                if (vr.node?.audio) {
                    vr.node.audio.volume = v;
                    if (vr.muted && v > 0)
                        vr.node.audio.muted = false;
                }
            }
            onPressedChanged: if (root.here) root.popouts.busy = pressed
        }

        Label {
            Layout.minimumWidth: 36
            horizontalAlignment: Text.AlignRight
            text: Math.round(vr.vol * 100) + "%"
            font.pixelSize: 11
            color: Theme.subtext
        }
    }

    MouseArea {
        anchors.fill: parent
        z: 40
        visible: root.outOpen || root.inOpen
        onClicked: { root.outOpen = false; root.inOpen = false; }
    }

    DeviceMenu {
        host: root
        anchorItem: outSel
        visible: root.outOpen
        model: root.sinks
        current: root.outNode
        onPicked: n => { Pipewire.preferredDefaultAudioSink = n; root.outOpen = false; }
    }

    DeviceMenu {
        host: root
        anchorItem: inSel
        visible: root.inOpen
        model: root.sources
        current: root.inNode
        onPicked: n => { Pipewire.preferredDefaultAudioSource = n; root.inOpen = false; }
    }

    ColumnLayout {
        id: col
        x: Theme.pad
        y: Theme.padTop
        width: root.implicitWidth - Theme.pad * 2
        spacing: 8

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                spacing: 12

                Text {
                    text: "\uf028"
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pixelSize: 16
                }
                Label {
                    text: "Sound"
                    font.pixelSize: 16
                    font.weight: Font.Bold
                    color: Theme.text
                }
            }

            SectionLabel { text: "OUTPUT" }

            Card {
                Layout.fillWidth: true
                implicitHeight: outCol.implicitHeight + 24

                ColumnLayout {
                    id: outCol
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    Selector {
                        id: outSel
                        label: root.nodeLabel(root.outNode)
                        open: root.outOpen
                        onClicked: { root.outOpen = !root.outOpen; root.inOpen = false; }
                    }
                    VolRow { node: root.outNode; glyph: "\uf028"; mutedGlyph: "\uf026" }
                }
            }

            SectionLabel { text: "INPUT" }

            Card {
                Layout.fillWidth: true
                implicitHeight: inCol.implicitHeight + 24

                ColumnLayout {
                    id: inCol
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    Selector {
                        id: inSel
                        label: root.nodeLabel(root.inNode)
                        open: root.inOpen
                        onClicked: { root.inOpen = !root.inOpen; root.outOpen = false; }
                    }
                    VolRow { node: root.inNode; glyph: "\uf130"; mutedGlyph: "\uf131" }
                }
            }

            SectionLabel { visible: root.apps.length > 0; text: "APPLICATIONS" }

            Card {
                visible: root.apps.length > 0
                Layout.fillWidth: true
                implicitHeight: Math.min(root.appsMaxHeight, appsCol.implicitHeight) + 24

                Flickable {
                    anchors.fill: parent
                    anchors.margins: 12
                    contentHeight: appsCol.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: appsCol
                        width: parent.width
                        spacing: 10

                        Repeater {
                            model: root.apps
                            delegate: ColumnLayout {
                                id: app
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: 4

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.leftMargin: 2

                                    Label {
                                        text: root.appName(app.modelData)
                                        font.pixelSize: 12
                                        font.weight: Font.Bold
                                        color: Theme.text
                                    }
                                    Item { Layout.fillWidth: true }
                                    Label {
                                        Layout.maximumWidth: 200
                                        text: root.mediaName(app.modelData)
                                        elide: Text.ElideRight
                                        font.pixelSize: 10
                                        color: Theme.subtext
                                    }
                                }
                                VolRow { node: app.modelData }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: 2
                implicitHeight: 42
                radius: Theme.radius
                color: more.containsMouse ? Qt.alpha(Theme.muted, 0.35) : Theme.surface
                Behavior on color { ColorAnimation { duration: Theme.anim } }

                Label {
                    anchors.centerIn: parent
                    text: "More options"
                    font.pixelSize: 13
                    font.weight: Font.Bold
                    color: Theme.text
                }

                MouseArea {
                    id: more
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.popouts.close();
                        Quickshell.execDetached(["pavucontrol"]);
                    }
                }
            }
        }
}
