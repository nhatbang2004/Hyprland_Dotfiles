import QtQuick

Canvas {
    id: root

    property real value: 0              // 0..1
    property real thickness: 2.6
    property bool full: false
    property color color: "white"
    property color trackColor: Qt.rgba(color.r, color.g, color.b, 0.18)

    implicitWidth: 24
    implicitHeight: 24
    antialiasing: true

    onValueChanged: requestPaint()
    onFullChanged: requestPaint()
    onColorChanged: requestPaint()
    onTrackColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const r = Math.max(1, Math.min(width, height) / 2 - thickness);
        const start = full ? -Math.PI / 2 : Math.PI * 0.75;
        const end = full ? Math.PI * 1.5 : Math.PI * 2.25;
        const v = Math.max(0, Math.min(1, value));

        ctx.lineCap = "round";
        ctx.lineWidth = thickness;

        ctx.beginPath();
        ctx.strokeStyle = trackColor;
        ctx.arc(width / 2, height / 2, r, start, end, false);
        ctx.stroke();

        if (v > 0.001) {
            ctx.beginPath();
            ctx.strokeStyle = color;
            ctx.arc(width / 2, height / 2, r, start, start + (end - start) * v, false);
            ctx.stroke();
        }
    }
}
