import QtQuick
import QtQuick.Controls

// A filter chip: 32 high drawn, 48 high to hit. Its width is the same selected
// or not, so that toggling never moves the chips beside it.
Button {
    id: chip

    property bool selected: false
    Tokens { id: tokens }

    readonly property color fillColor: selected ? tokens.primaryContainer : "transparent"
    readonly property color labelColor: selected ? tokens.contentOnPrimaryContainer : tokens.text

    implicitWidth: Math.max(48, metrics.advanceWidth + 12 + 12 + 22)
    implicitHeight: 48
    topInset: 8
    bottomInset: 8
    padding: 0
    highlighted: selected
    font.pixelSize: 14
    font.weight: Font.Medium
    font.capitalization: Font.MixedCase
    Accessible.checkable: true
    Accessible.checked: selected

    TextMetrics {
        id: metrics
        font: chip.font
        text: chip.text
    }

    contentItem: Item {
        Row {
            anchors.centerIn: parent
            spacing: 6
            SymbolIcon {
                anchors.verticalCenter: parent.verticalCenter
                visible: chip.selected
                kind: "check"
                width: 16
                height: 16
                color: chip.labelColor
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: chip.text
                font: chip.font
                color: chip.labelColor
            }
        }
    }
    background: Rectangle {
        radius: 8
        color: chip.down ? Qt.tint(chip.fillColor, tokens.pressed) : chip.fillColor
        border.width: chip.visualFocus ? 2 : chip.selected ? 0 : 1
        border.color: chip.visualFocus ? tokens.primary : tokens.outline
        Behavior on color { ColorAnimation { duration: chip.down ? 0 : 100 } }
    }
}
