import QtQuick
import QtQuick.Controls

// An icon and a title, centered a little above the middle of its parent.
// Children (a button) go below the title.
Column {
    id: empty

    property string title
    property string iconKind: "stop"
    default property alias actions: extra.data
    Tokens { id: tokens }

    anchors.centerIn: parent
    anchors.verticalCenterOffset: parent ? -parent.height * 0.1 : 0
    width: Math.min(280, (parent ? parent.width : 280) - 48)
    spacing: 12

    SymbolIcon {
        anchors.horizontalCenter: parent.horizontalCenter
        kind: empty.iconKind
        width: 64
        height: 64
        color: tokens.textTertiary
    }
    Label {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: empty.title
        color: tokens.text
        font.pixelSize: 18
        font.weight: Font.Medium
    }
    Column {
        id: extra
        anchors.horizontalCenter: parent.horizontalCenter
    }
}
