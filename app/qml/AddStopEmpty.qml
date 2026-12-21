import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// An icon, a title and a line of help, for a search that has nothing to show.
ColumnLayout {
    id: empty
    property string title
    property string body
    Tokens { id: tokens }
    IosTokens { id: iosTokens }
    readonly property bool ios: Qt.platform.os === "ios"

    spacing: ios ? 6 : 8
    SymbolIcon {
        kind: empty.ios ? "search" : "stop"
        color: empty.ios ? iosTokens.labelTertiary : tokens.textTertiary
        Layout.preferredWidth: empty.ios ? 44 : 64
        Layout.preferredHeight: empty.ios ? 44 : 64
        Layout.alignment: Qt.AlignHCenter
    }
    Label {
        text: empty.title
        color: empty.ios ? iosTokens.label : tokens.text
        font.pixelSize: empty.ios ? 20 : 18
        font.weight: empty.ios ? Font.DemiBold : Font.Medium
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        Layout.fillWidth: true
        Layout.topMargin: 8
    }
    Label {
        text: empty.body
        color: empty.ios ? iosTokens.labelSecondary : tokens.textSecondary
        font.pixelSize: empty.ios ? 15 : 14
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
}
