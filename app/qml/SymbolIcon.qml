import QtQuick

// The icons of the app, drawn so that they do not depend on a font having the
// symbol. One family on a 24 grid: 2 point strokes with round ends. Blue on iOS,
// which keeps its own drawing of "refresh" and "info"; the text color elsewhere.
Canvas {
    id: icon

    readonly property bool ios: Qt.platform.os === "ios"
    // back, chevron, close, add, info, cities, refresh, delete, star, search,
    // check, warning, stop, lock, eye, eye-off, open, layers, map, code, document
    property string kind: "refresh"
    property bool filled: false
    property color color: ios ? iosTokens.tint : tokens.text
    implicitWidth: 24
    implicitHeight: 24

    Tokens { id: tokens }
    IosTokens { id: iosTokens }

    onColorChanged: requestPaint()
    onKindChanged: requestPaint()
    onFilledChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    // Draws the shapes that iOS has always had.
    function paintIos(ctx, s, c) {
        ctx.lineWidth = s * 0.09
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

    // A path through points given on the 24 grid.
    function line(ctx, k, pts, close) {
        ctx.beginPath()
        ctx.moveTo(pts[0] * k, pts[1] * k)
        for (let i = 2; i < pts.length; i += 2)
            ctx.lineTo(pts[i] * k, pts[i + 1] * k)
        if (close)
            ctx.closePath()
        ctx.stroke()
    }

    function dot(ctx, k, x, y, r) {
        ctx.beginPath()
        ctx.arc(x * k, y * k, r * k, 0, 2 * Math.PI)
        ctx.fill()
    }

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        const s = Math.min(width, height)
        const c = s / 2
        ctx.translate((width - s) / 2, (height - s) / 2)
        ctx.strokeStyle = color
        ctx.fillStyle = color
        ctx.lineCap = "round"
        ctx.lineJoin = "round"
        if (ios && (kind === "info" || kind === "refresh")) {
            paintIos(ctx, s, c)
            return
        }
        const k = s / 24
        ctx.lineWidth = 2 * k
        switch (kind) {
        case "back":
            line(ctx, k, [20, 12, 4, 12])
            line(ctx, k, [11, 5, 4, 12, 11, 19])
            break
        case "chevron":
            line(ctx, k, [9, 5, 16, 12, 9, 19])
            break
        case "close":
            line(ctx, k, [6, 6, 18, 18])
            line(ctx, k, [18, 6, 6, 18])
            break
        case "add":
            line(ctx, k, [12, 5, 12, 19])
            line(ctx, k, [5, 12, 19, 12])
            break
        case "info":
            ctx.beginPath()
            ctx.arc(12 * k, 12 * k, 9.5 * k, 0, 2 * Math.PI)
            ctx.stroke()
            dot(ctx, k, 12, 7.8, 1.2)
            line(ctx, k, [12, 11, 12, 17])
            break
        case "cities":
            line(ctx, k, [4, 20, 4, 11, 9.5, 11])
            line(ctx, k, [9.5, 20, 9.5, 4, 15.5, 4, 15.5, 20])
            line(ctx, k, [15.5, 14, 20, 14, 20, 20])
            line(ctx, k, [3, 20.5, 21, 20.5])
            dot(ctx, k, 12.5, 8.5, 1)
            dot(ctx, k, 12.5, 13, 1)
            break
        case "refresh": {
            const r = 7.5 * k
            const start = -50 * Math.PI / 180
            ctx.beginPath()
            ctx.arc(12 * k, 12 * k, r, start, 270 * Math.PI / 180)
            ctx.stroke()
            const ex = 12 * k + r * Math.cos(start)
            const ey = 12 * k + r * Math.sin(start)
            line(ctx, 1, [ex + 4.5 * k, ey - 0.5 * k, ex, ey, ex + 0.5 * k, ey + 4.5 * k])
            break
        }
        case "delete":
            line(ctx, k, [5, 7, 19, 7])
            line(ctx, k, [9.5, 7, 9.5, 4.5, 14.5, 4.5, 14.5, 7])
            line(ctx, k, [7, 7, 8, 19.5, 16, 19.5, 17, 7])
            line(ctx, k, [10.5, 11, 10.5, 16])
            line(ctx, k, [13.5, 11, 13.5, 16])
            break
        case "star": {
            const pts = []
            for (let i = 0; i < 10; i++) {
                const a = -Math.PI / 2 + i * Math.PI / 5
                const rr = i % 2 === 0 ? 9.5 : 4.2
                pts.push(12 + rr * Math.cos(a), 12.6 + rr * Math.sin(a))
            }
            line(ctx, k, pts, true)
            if (filled) {
                ctx.beginPath()
                ctx.moveTo(pts[0] * k, pts[1] * k)
                for (let i = 2; i < pts.length; i += 2)
                    ctx.lineTo(pts[i] * k, pts[i + 1] * k)
                ctx.closePath()
                ctx.fill()
            }
            break
        }
        case "search":
            ctx.beginPath()
            ctx.arc(10.5 * k, 10.5 * k, 6.5 * k, 0, 2 * Math.PI)
            ctx.stroke()
            line(ctx, k, [15.3, 15.3, 20, 20])
            break
        case "check":
            line(ctx, k, [5, 12.5, 10, 17.5, 19, 7.5])
            break
        case "warning":
            line(ctx, k, [12, 4, 21, 19.5, 3, 19.5], true)
            line(ctx, k, [12, 10, 12, 14.5])
            dot(ctx, k, 12, 17.2, 1.1)
            break
        case "stop":
            // A stop sign with a clock face on a post.
            ctx.lineWidth = 1.5 * k
            line(ctx, k, [12, 22, 12, 12])
            ctx.beginPath()
            ctx.arc(12 * k, 7 * k, 6 * k, 0, 2 * Math.PI)
            ctx.stroke()
            line(ctx, k, [12, 7, 12, 4])
            line(ctx, k, [12, 7, 14.5, 8.5])
            break
        case "lock": {
            const x0 = 5 * k, y0 = 10.5 * k, x1 = 19 * k, y1 = 20.5 * k, rr = 2.5 * k
            ctx.beginPath()
            ctx.moveTo(x0 + rr, y0)
            ctx.lineTo(x1 - rr, y0)
            ctx.arcTo(x1, y0, x1, y0 + rr, rr)
            ctx.lineTo(x1, y1 - rr)
            ctx.arcTo(x1, y1, x1 - rr, y1, rr)
            ctx.lineTo(x0 + rr, y1)
            ctx.arcTo(x0, y1, x0, y1 - rr, rr)
            ctx.lineTo(x0, y0 + rr)
            ctx.arcTo(x0, y0, x0 + rr, y0, rr)
            ctx.closePath()
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(8 * k, 10.5 * k)
            ctx.lineTo(8 * k, 7.5 * k)
            ctx.arc(12 * k, 7.5 * k, 4 * k, Math.PI, 2 * Math.PI)
            ctx.lineTo(16 * k, 10.5 * k)
            ctx.stroke()
            dot(ctx, k, 12, 15.5, 1.2)
            break
        }
        case "open":
            line(ctx, k, [11, 6, 5, 6, 5, 19, 18, 19, 18, 13])
            line(ctx, k, [14, 4, 20, 4, 20, 10])
            line(ctx, k, [20, 4, 11, 13])
            break
        case "layers":
            line(ctx, k, [12, 3, 21, 8, 12, 13, 3, 8], true)
            line(ctx, k, [3, 12.5, 12, 17.5, 21, 12.5])
            line(ctx, k, [3, 16.5, 12, 21.5, 21, 16.5])
            break
        case "map":
            line(ctx, k, [3, 6, 9, 4, 15, 6, 21, 4, 21, 18, 15, 20, 9, 18, 3, 20], true)
            line(ctx, k, [9, 4, 9, 18])
            line(ctx, k, [15, 6, 15, 20])
            break
        case "code":
            line(ctx, k, [8, 7, 3, 12, 8, 17])
            line(ctx, k, [16, 7, 21, 12, 16, 17])
            line(ctx, k, [14, 5, 10, 19])
            break
        case "document":
            line(ctx, k, [6, 3, 14, 3, 19, 8, 19, 21, 6, 21], true)
            line(ctx, k, [14, 3, 14, 8, 19, 8])
            line(ctx, k, [9, 13, 16, 13])
            line(ctx, k, [9, 17, 16, 17])
            break
        case "eye":
        case "eye-off":
            ctx.beginPath()
            ctx.moveTo(2 * k, 12 * k)
            ctx.quadraticCurveTo(12 * k, 4 * k, 22 * k, 12 * k)
            ctx.quadraticCurveTo(12 * k, 20 * k, 2 * k, 12 * k)
            ctx.closePath()
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(12 * k, 12 * k, 3 * k, 0, 2 * Math.PI)
            ctx.stroke()
            if (kind === "eye-off")
                line(ctx, k, [4, 20, 20, 4])
            break
        }
    }
}
