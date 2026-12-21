import QtQuick
import QtQuick.Controls

// A filter capsule of iOS: pale grey, or blue when chosen. 32 drawn, 44 to hit.
// The width is the same either way, so that choosing one moves nothing.
Button {
    id: chip

    property bool selected: false

    IosTokens { id: tk }
    // Measured in the heavier weight that a chosen chip has.
    TextMetrics {
        id: metrics
        text: chip.text
        font.pixelSize: tk.subheadline
        font.weight: Font.DemiBold
    }

    implicitHeight: 44
    implicitWidth: Math.max(44, metrics.advanceWidth + 28)
    topInset: 6
    bottomInset: 6
    leftPadding: 14
    rightPadding: 14
    topPadding: 0
    bottomPadding: 0
    hoverEnabled: false
    font.pixelSize: tk.subheadline
    font.weight: selected ? Font.DemiBold : Font.Medium

    Accessible.checkable: true
    Accessible.checked: selected

    contentItem: Label {
        text: chip.text
        font: chip.font
        color: chip.selected ? tk.contentOnTint : tk.label
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    background: Rectangle {
        radius: height / 2
        color: chip.selected ? tk.tint
             : chip.down ? Qt.tint(tk.fill, Qt.rgba(0, 0, 0, 0.12)) : tk.fill
        opacity: chip.selected && chip.down ? 0.8 : 1
        border.width: chip.visualFocus ? 2 : 0
        border.color: tk.tint
    }
}
