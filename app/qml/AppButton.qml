import QtQuick
import QtQuick.Controls

// A pill button: kind is "primary", "tonal" or "text". 40 high; give it a
// 48 high row where it is a main action.
Button {
    id: button

    property string kind: "tonal"
    Tokens { id: tokens }
    // On iOS the button is the capsule of its own system: a blue fill, a pale
    // blue one, or none, 50 high, and it dims while pressed.
    readonly property bool ios: Qt.platform.os === "ios"
    IosTokens { id: tk }

    readonly property color fill: ios ? (kind === "primary" ? tk.tint
                                         : kind === "tonal" ? Qt.alpha(tk.tint, 0.15) : "transparent")
                                 : kind === "primary" ? tokens.primary
                                 : kind === "tonal" ? tokens.primaryContainer : "transparent"
    readonly property color labelColor: ios ? (kind === "primary" ? tk.contentOnTint : tk.tint)
                                       : kind === "primary" ? tokens.contentOnPrimary
                                       : kind === "tonal" ? tokens.contentOnPrimaryContainer : tokens.primary

    opacity: ios && down ? 0.6 : 1
    implicitHeight: ios ? (kind === "text" ? 44 : 50) : 40
    implicitWidth: Math.max(64, contentItem.implicitWidth + 40)
    leftPadding: 20
    rightPadding: 20
    topPadding: 0
    bottomPadding: 0
    font.pixelSize: ios ? tk.body : 14
    font.weight: ios ? (kind === "primary" ? Font.DemiBold : Font.Normal) : Font.Medium
    font.capitalization: Font.MixedCase

    contentItem: Label {
        text: button.text
        font: button.font
        color: button.enabled ? button.labelColor
             : button.ios ? tk.labelTertiary : Qt.alpha(tokens.text, 0.38)
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    background: Rectangle {
        radius: height / 2
        color: !button.enabled ? (button.kind === "text" ? "transparent"
                                  : button.ios ? tk.fill : Qt.alpha(tokens.text, 0.12))
             : button.ios ? button.fill
             : button.down ? Qt.tint(button.fill, button.kind === "text" ? Qt.alpha(tokens.primary, 0.12)
                                                                         : Qt.alpha(button.labelColor, 0.12))
             : button.fill
    }
}
