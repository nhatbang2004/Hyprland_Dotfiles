pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "."
Singleton {
    id: root

    // Geometry
    readonly property int radius: 10
    readonly property int radiusLarge: 15
    readonly property int spacing: 8
    readonly property int padding: 6

    // Typography
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int fontSizeSmall: 12
    readonly property int fontSizeNormal: 14
    readonly property int fontSizeLarge: 16
    readonly property int fontSizeIconSmall: 18
    readonly property int fontSizeIcon: 22
    readonly property int fontSizeIconLarge: 28

    // Animations
    readonly property int animDurationShort: 100
    readonly property int animDuration: 200
    readonly property int animDurationLong: 400
    readonly property int animHover: 300
    readonly property int animSwitch: 140
    readonly property int popoutCloseDelay: 280
    readonly property real animPopupFromScale: 0.92
    readonly property int animPopupEasing: Easing.OutExpo



    // Notifications
    readonly property int notifWidth: 350
    readonly property int notifImageSize: 40
    readonly property int notifTimeout: 5000
    readonly property int notifSpacing: 10
    readonly property int notifMaxPopups: 4

    // Shadow
    readonly property bool shadowEnabled: true
    readonly property real shadowStrength: 1
    readonly property bool lightBackground: backgroundColor.hslLightness > 0.5
    readonly property real shadowBlur: lightBackground ? 28 : 20
    readonly property real shadowOffset: lightBackground ? 2 : 1
    readonly property color shadowColor: Qt.rgba(0, 0, 0, Math.min(0.44, (lightBackground ? 0.22 : 0.4) * shadowStrength))
    readonly property real shadowPad: shadowEnabled ? shadowBlur + shadowOffset : 0

    // Bar geometry
    readonly property int barHeight: 33
    readonly property bool barOnBottom: false
    readonly property bool barIslands: false
    readonly property bool barFloating: false
    readonly property int barMargin: 0
    readonly property int barReservedHeight: barHeight + barMargin
    readonly property int barIslandHeight: barHeight - padding
    readonly property int barButtonHeight: barIslandHeight - Math.round(padding * 2 / 3)
    readonly property bool barShowNotifications: true

    // Media
    readonly property bool barShowMedia: true
    readonly property int mediaWidgetWidth: 236
    readonly property int mediaWidgetCompactWidth: 118
    readonly property int mediaCavaWidth: 64
    readonly property int mediaPanelWidth: 540

    // Bar extras
    readonly property int barIconSize: 14
    readonly property int workspaceCount: 5
    readonly property int workspaceScrollThrottle: 120
    readonly property int trayIconSize: 16
    readonly property int trayItemSize: 22
    readonly property int trayItemRadius: 6
    readonly property int trayMenuWidth: 260
    readonly property int trayMenuMaxHeight: 440
    readonly property int trayMenuRadius: 14
    readonly property var trayHiddenKeywords: ["blueman", "bluetooth"]
    readonly property int popoutPadding: 18
    readonly property int popoutPaddingTop: 14

    // Colors (defaults; customize here or via state.json)
    readonly property color backgroundColor: Colors.md3.background
    readonly property real backgroundOpacity: 0.9
    readonly property color backgroundTransparentColor: Qt.alpha(backgroundColor, backgroundOpacity)
    readonly property color surface0Color: Colors.md3.surface_container
    readonly property color surface1Color: Colors.md3.surface_container_high
    readonly property color surface2Color: Colors.md3.surface_container_highest
    readonly property color textReverseColor: Colors.md3.background
    readonly property color textColor: Colors.md3.primary_fixed
    readonly property color subtextColor: Colors.md3.on_surface_variant
    readonly property color accentColor: Colors.md3.primary
    readonly property color mutedColor: Colors.md3.secondary
    readonly property color warningColor: Colors.md3.tertiary
    readonly property color errorColor: Colors.md3.error
    readonly property color cardColor: Qt.alpha(surface0Color, backgroundOpacity)
    readonly property color cardHoverColor: Qt.alpha(surface1Color, backgroundOpacity)
    readonly property bool themeTransitioning: false
}
