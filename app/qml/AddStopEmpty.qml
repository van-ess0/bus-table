import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// An icon, a title and a line of help, for a search that has nothing to show.
ColumnLayout {
    id: empty
    property string title
    property string body
    Tokens { id: tokens }

    spacing: 8
    SymbolIcon {
        kind: "stop"
        color: tokens.textTertiary
        Layout.preferredWidth: 64
        Layout.preferredHeight: 64
        Layout.alignment: Qt.AlignHCenter
    }
    Label {
        text: empty.title
        color: tokens.text
        font.pixelSize: 18
        font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        Layout.fillWidth: true
        Layout.topMargin: 8
    }
    Label {
        text: empty.body
        color: tokens.textSecondary
        font.pixelSize: 14
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
}
