pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.config

// System tray with self-drawn menus (QsMenuOpener).
// One shared popup: clicking another icon while a menu is open switches straight
// to that icon. Click-away closes it; the bar itself is left uncovered so icons
// stay clickable in a single press. Everything resolves from Config.qml.
RowLayout {
    id: root

    // true: left click opens the menu; false: left click activates, right click opens menu.
    property bool leftClickOpensMenu: true

    property var activeItem: null
    property Item activeAnchor: null
    property var menuHandle: null
    property var menuStack: []

    function isHidden(item) {
        const s = ((item.id ?? "") + " " + (item.title ?? "")).toLowerCase();
        return Config.trayHiddenKeywords.some(k => s.includes(k));
    }

    function openMenu(item, anchor) {
        if (menuPopup.visible && activeItem === item) {
            closeMenu();
            return;
        }
        // Switch directly from another icon's menu, no close/reopen flicker
        menuHandle = null;
        menuStack = [];
        activeItem = item;
        activeAnchor = anchor;
        menuPopup.visible = true;
        if (menuPopup.anchor.updateAnchor)
            menuPopup.anchor.updateAnchor();
    }

    function closeMenu() {
        menuPopup.visible = false;
        activeItem = null;
        activeAnchor = null;
        menuHandle = null;
        menuStack = [];
    }

    function goBack() {
        if (menuStack.length === 0)
            return;
        const last = menuStack[menuStack.length - 1];
        menuStack = menuStack.slice(0, -1);
        menuHandle = last ?? null;
    }

    spacing: Config.spacing
    visible: SystemTray.items.values.some(i => !isHidden(i))

    // Close the menu if its application exits
    Connections {
        target: SystemTray.items
        function onValuesChanged() {
            if (root.activeItem && !SystemTray.items.values.includes(root.activeItem))
                root.closeMenu();
        }
    }

    Repeater {
        model: SystemTray.items

        delegate: MouseArea {
            id: item
            required property SystemTrayItem modelData

            readonly property bool active: menuPopup.visible && root.activeItem === modelData

            visible: !root.isHidden(modelData)
            implicitWidth: Config.trayItemSize
            implicitHeight: Config.trayItemSize
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

            onClicked: ev => {
                if (ev.button === Qt.MiddleButton) {
                    modelData.secondaryActivate();
                    return;
                }
                const wantMenu = ev.button === Qt.RightButton || root.leftClickOpensMenu || modelData.onlyMenu;
                if (wantMenu && modelData.hasMenu) {
                    root.openMenu(modelData, item);
                } else {
                    root.closeMenu();
                    modelData.activate();
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: Config.trayItemRadius
                color: "transparent"

                Behavior on color {
                    ColorAnimation { duration: Config.animDurationShort }
                }
            }

            IconImage {
                anchors.centerIn: parent
                implicitSize: Config.trayIconSize
                source: item.modelData.icon
            }
        }
    }

    // Transparent layer over everything except the bar, so outside clicks close the menu
    PanelWindow {
        id: clickAway

        screen: QsWindow.window?.screen ?? null
        visible: menuPopup.visible
        color: "transparent"
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        margins {
            top: Config.barHeight
        }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "bar:tray-click-away"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: root.closeMenu()
        }
    }

    QsMenuOpener {
        id: opener
        menu: root.menuHandle ?? root.activeItem?.menu ?? null
    }

    PopupWindow {
        id: menuPopup

        anchor.item: root.activeAnchor
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.adjustment: PopupAdjustment.Slide
        // No grabFocus: it would swallow the click that switches tray icons.

        implicitWidth: Config.trayMenuWidth
        implicitHeight: Math.min(Config.trayMenuMaxHeight, menuCol.implicitHeight + 12) + 6
        color: "transparent"
        visible: false

        Rectangle {
            anchors.fill: parent
            anchors.topMargin: 6
            radius: Config.trayMenuRadius
            color: Config.backgroundColor
            border.color: Config.surface2Color
            border.width: 1

            Flickable {
                anchors.fill: parent
                clip: true
                contentHeight: menuCol.implicitHeight + 12
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: menuCol
                    x: 6
                    y: 6
                    width: parent.width - 12
                    spacing: 2

                    // Back row for submenus
                    Rectangle {
                        visible: root.menuStack.length > 0
                        Layout.fillWidth: true
                        implicitHeight: 32
                        radius: Config.radius - 2
                        color: backArea.containsMouse ? Config.surface2Color : "transparent"

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: "\uf053   Back"
                            color: Config.textColor
                            font.family: Config.font
                            font.pixelSize: Config.fontSizeSmall
                        }
                        MouseArea {
                            id: backArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.goBack()
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.leftMargin: 10
                        Layout.rightMargin: 10
                        Layout.topMargin: 4
                        text: root.activeItem?.tooltipTitle || root.activeItem?.title || root.activeItem?.id || "Tray"
                        elide: Text.ElideRight
                        color: Config.textColor
                        font.family: Config.font
                        font.pixelSize: Config.fontSizeSmall + 1
                        font.bold: true
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.topMargin: 2
                        Layout.bottomMargin: 2
                        implicitHeight: 1
                        color: Config.surface2Color
                    }

                    Repeater {
                        model: opener.children

                        delegate: Rectangle {
                            id: entry
                            required property var modelData

                            readonly property bool sep: modelData.isSeparator === true
                            readonly property bool usable: !sep && modelData.enabled !== false

                            Layout.fillWidth: true
                            implicitHeight: sep ? 1 : 32
                            radius: sep ? 0 : Config.radius - 2
                            color: sep ? Config.surface2Color
                                : area.containsMouse && usable ? Config.surface2Color
                                : "transparent"

                            RowLayout {
                                visible: !entry.sep
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 8

                                Text {
                                    Layout.preferredWidth: 12
                                    text: entry.modelData.buttonType !== QsMenuButtonType.None
                                        && entry.modelData.checkState === Qt.Checked ? "\uf00c" : ""
                                    color: Config.accentColor
                                    font.family: Config.font
                                    font.pixelSize: Config.fontSizeSmall - 1
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: entry.modelData.text ?? ""
                                    elide: Text.ElideRight
                                    color: entry.usable ? Config.textColor : Config.mutedColor
                                    font.family: Config.font
                                    font.pixelSize: Config.fontSizeSmall
                                }
                                Text {
                                    visible: entry.modelData.hasChildren === true
                                    text: "\uf054"
                                    color: Config.mutedColor
                                    font.family: Config.font
                                    font.pixelSize: Config.fontSizeSmall - 2
                                }
                            }

                            MouseArea {
                                id: area
                                anchors.fill: parent
                                enabled: entry.usable
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (entry.modelData.hasChildren) {
                                        root.menuStack = [...root.menuStack, root.menuHandle];
                                        root.menuHandle = entry.modelData;
                                    } else {
                                        entry.modelData.triggered();
                                        root.closeMenu();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
