import QtQuick
import QtQuick.Controls

// A pill button: kind is "primary", "tonal" or "text". 40 high; give it a
// 48 high row where it is a main action.
Button {
    id: button

    property string kind: "tonal"
    Tokens { id: tokens }

    readonly property color fill: kind === "primary" ? tokens.primary
                                 : kind === "tonal" ? tokens.primaryContainer : "transparent"
    readonly property color labelColor: kind === "primary" ? tokens.contentOnPrimary
                                       : kind === "tonal" ? tokens.contentOnPrimaryContainer : tokens.primary

    implicitHeight: 40
    implicitWidth: Math.max(64, contentItem.implicitWidth + 40)
    leftPadding: 20
    rightPadding: 20
    topPadding: 0
    bottomPadding: 0
    font.pixelSize: 14
    font.weight: Font.Medium
    font.capitalization: Font.MixedCase

    contentItem: Label {
        text: button.text
        font: button.font
        color: button.enabled ? button.labelColor : Qt.alpha(tokens.text, 0.38)
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    background: Rectangle {
        radius: height / 2
        color: !button.enabled ? (button.kind === "text" ? "transparent" : Qt.alpha(tokens.text, 0.12))
             : button.down ? Qt.tint(button.fill, button.kind === "text" ? Qt.alpha(tokens.primary, 0.12)
                                                                         : Qt.alpha(button.labelColor, 0.12))
             : button.fill
    }
}
