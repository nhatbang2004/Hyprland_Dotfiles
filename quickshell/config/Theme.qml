pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config

// Compatibility layer for the widgets ported from quickshell-dots.
// Every colour, size and duration resolves back to Config.qml.
Singleton {
    id: root

    // Colours
    readonly property color accent: Config.accentColor
    readonly property color secondary: Config.subtextColor
    readonly property color bg: Config.backgroundTransparentColor
    readonly property color surface: Config.surface0Color
    readonly property color text: Config.textColor
    readonly property color subtext: Config.subtextColor
    readonly property color muted: Config.mutedColor
    readonly property color urgent: Config.errorColor

    // Typography
    readonly property string font: Config.font

    // Geometry
    readonly property int barHeight: Config.barHeight
    readonly property int radius: Config.radius
    readonly property int pad: Config.popoutPadding
    readonly property int padTop: Config.popoutPaddingTop

    // Motion
    readonly property int anim: Config.animDuration
    readonly property int animHover: Config.animHover
    readonly property int animSwitch: Config.animSwitch
    readonly property int popoutClose: Config.popoutCloseDelay
    readonly property int animPanel: Config.animDurationLong
    readonly property int animSpatial: Config.animDurationLong
    readonly property real speed: 1
    readonly property string motionStyle: "slide"

    // Material 3 curves (same preset quickshell-dots calls "m3")
    readonly property list<real> emphasized: [0.05, 0, 0.133, 0.06, 0.167, 0.4, 0.208, 0.82, 0.25, 1, 1, 1]
    readonly property list<real> emphasizedDecel: [0.05, 0.7, 0.1, 1, 1, 1]
    readonly property list<real> emphasizedAccel: [0.3, 0, 0.8, 0.15, 1, 1]
    readonly property list<real> spatial: [0.38, 1.21, 0.22, 1, 1, 1]

    function revealOpacity(p) {
        return 1;
    }

    function revealScale(p) {
        return 1;
    }
}
