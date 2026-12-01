import QtQuick
import Quickshell.Services.UPower
import qs.config
import qs.components

Row {
    id: root

    readonly property UPowerDevice dev: UPower.displayDevice
    readonly property int pct: Math.round((dev?.percentage ?? 0) * 100)
    readonly property bool charging: dev?.state === UPowerDeviceState.Charging
                                  || dev?.state === UPowerDeviceState.FullyCharged
    readonly property bool hasBattery: dev?.isLaptopBattery ?? false
    readonly property bool low: hasBattery && !charging && pct <= 15
    readonly property bool hovered: hover.hovered
    property bool lit: false
    property var popouts: null

    anchors.verticalCenter: parent.verticalCenter
    spacing: 7

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }

    // Without a battery the button shows the power profile instead
    readonly property string icon: {
        if (!hasBattery)
            return PowerProfiles.profile === PowerProfile.PowerSaver ? "energy_savings_leaf"
                 : PowerProfiles.profile === PowerProfile.Performance ? "speed" : "balance";
        const p = dev?.percentage ?? 0;
        if (p >= 1)
            return charging ? "battery_charging_full" : "battery_full";
        let level = Math.floor(p * 7);
        // Material has no charging_40 or charging_70
        if (charging && (level === 4 || level === 1))
            level--;
        return charging ? `battery_charging_${(level + 3) * 10}` : `battery_${level}_bar`;
    }

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: Config.barIconSize
        text: root.icon
        color: root.low ? Config.errorColor : (root.lit || root.hovered) ? Config.accentColor : Config.textColor
        Behavior on color { ColorAnimation { duration: Config.animDuration } }
    }

    // TapHandler instead of MouseArea: the root is a Row, so an overlay child
    // would be laid out as another row item.
    TapHandler {
        acceptedButtons: Qt.LeftButton
        onTapped: if (root.popouts) root.popouts.toggle("battery", root)
    }
}
