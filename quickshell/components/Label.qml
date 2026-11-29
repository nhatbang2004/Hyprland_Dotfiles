import QtQuick
import qs.config

Text {
    font.family: Config.font
    font.pixelSize: Config.fontSizeNormal
    font.weight: Font.Medium
    font.features: ({ tnum: 1 })
    color: Config.textColor
    verticalAlignment: Text.AlignVCenter
}
