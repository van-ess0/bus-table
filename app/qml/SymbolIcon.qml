import QtQuick

// A round-arrow "refresh" or an "info" sign, drawn so that it does not depend
// on a font having the symbol. Blue on iOS, white on the toolbars of Material.
Canvas {
    id: icon

    property string kind: "refresh"
    property color color: Qt.platform.os === "ios" ? "#007aff" : "white"
    implicitWidth: 24
    implicitHeight: 24

    onColorChanged: requestPaint()
    onKindChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        const s = Math.min(width, height)
        const c = s / 2
        ctx.translate((width - s) / 2, (height - s) / 2)
        ctx.strokeStyle = color
        ctx.fillStyle = color
        ctx.lineWidth = s * 0.09
        ctx.lineCap = "round"
        if (kind === "info") {
            ctx.beginPath()
            ctx.arc(c, c, s * 0.44, 0, 2 * Math.PI)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(c, s * 0.29, s * 0.055, 0, 2 * Math.PI)
            ctx.fill()
            ctx.beginPath()
            ctx.moveTo(c, s * 0.43)
            ctx.lineTo(c, s * 0.72)
            ctx.stroke()
        } else {
            // Most of a circle, open at the top right, with an arrow head at its end.
            const r = s * 0.36
            const start = -0.2 * Math.PI
            const end = 1.6 * Math.PI
            ctx.beginPath()
            ctx.arc(c, c, r, start, end)
            ctx.stroke()
            const ex = c + r * Math.cos(start)
            const ey = c + r * Math.sin(start)
            ctx.beginPath()
            ctx.moveTo(ex + s * 0.17, ey - s * 0.03)
            ctx.lineTo(ex, ey - s * 0.02)
            ctx.lineTo(ex + s * 0.03, ey + s * 0.17)
            ctx.stroke()
        }
    }
}
