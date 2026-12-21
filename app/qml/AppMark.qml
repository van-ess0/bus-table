import QtQuick

// The app icon, drawn from the motif in design/icon-motif.svg. Original artwork, MIT.
Item {
    id: root
    property real size: 112
    property bool dark: Application.styleHints.colorScheme === Qt.ColorScheme.Dark
    width: size
    height: size
    Accessible.ignored: true

    Rectangle {
        anchors.fill: parent
        radius: root.size * 0.25
        color: "#00796b"
        border.width: root.dark ? 1 : 0
        border.color: Qt.rgba(1, 1, 1, 0.12)
    }
    Canvas {
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            const k = 72 / 676 * root.size / 112
            ctx.translate(width / 2, height / 2)
            ctx.scale(k, k)
            // centred on the bus (x 248 to 736, pantograph to wheels), not on the clock
            ctx.translate(-492, -506.5)
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            // pantograph
            ctx.strokeStyle = "#ffb300"
            ctx.lineWidth = 30
            ctx.beginPath()
            ctx.moveTo(372, 176)
            ctx.lineTo(612, 176)
            ctx.moveTo(492, 176)
            ctx.lineTo(428, 244)
            ctx.lineTo(492, 300)
            ctx.stroke()
            // wheels
            ctx.fillStyle = "#263238"
            ctx.beginPath()
            ctx.roundedRect(318, 756, 84, 96, 28, 28)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(582, 756, 84, 96, 28, 28)
            ctx.fill()
            // body, destination sign, windscreen
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.roundedRect(248, 286, 488, 508, 104, 104)
            ctx.fill()
            ctx.fillStyle = "#ffb300"
            ctx.beginPath()
            ctx.roundedRect(382, 330, 220, 52, 26, 26)
            ctx.fill()
            ctx.fillStyle = "#004d40"
            ctx.beginPath()
            ctx.roundedRect(304, 416, 376, 206, 42, 42)
            ctx.fill()
            ctx.globalAlpha = 0.55
            ctx.fillStyle = "#26a69a"
            ctx.beginPath()
            ctx.moveTo(352, 622)
            ctx.lineTo(486, 416)
            ctx.lineTo(562, 416)
            ctx.lineTo(428, 622)
            ctx.closePath()
            ctx.fill()
            ctx.globalAlpha = 1
            // headlight and stripe
            ctx.fillStyle = "#ff7043"
            ctx.beginPath()
            ctx.arc(344, 708, 34, 0, 2 * Math.PI)
            ctx.fill()
            ctx.fillStyle = "#b2dfdb"
            ctx.beginPath()
            ctx.roundedRect(420, 692, 116, 32, 16, 16)
            ctx.fill()
            // clock
            ctx.beginPath()
            ctx.arc(714, 716, 148, 0, 2 * Math.PI)
            ctx.fillStyle = "#ffb300"
            ctx.fill()
            ctx.strokeStyle = "#00695c"
            ctx.lineWidth = 30
            ctx.stroke()
            ctx.strokeStyle = "#263238"
            ctx.beginPath()
            ctx.moveTo(714, 640)
            ctx.lineTo(714, 716)
            ctx.lineTo(772, 750)
            ctx.stroke()
        }
    }
}
