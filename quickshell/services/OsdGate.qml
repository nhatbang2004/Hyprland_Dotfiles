pragma Singleton

import QtQuick
import Quickshell

// Keeps an OSD from repeating a level the volume panel already shows.
Singleton {
    property bool volumePanel: false
    readonly property bool volume: volumePanel
}
