import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// A message that something failed, above the content it concerns. Hidden when
// the text is empty. In a ColumnLayout it spans the width with 16 / 8 margins.
Rectangle {
    id: banner

    property string text
    Tokens { id: tokens }

    visible: text !== ""
    radius: 12
    color: tokens.errorContainer
    implicitHeight: row.implicitHeight + 24
    Layout.fillWidth: true
    Layout.leftMargin: 16
    Layout.rightMargin: 16
    Layout.topMargin: 8
    Layout.bottomMargin: 8

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12
        SymbolIcon {
            kind: "warning"
            Layout.preferredWidth: 20
            Layout.preferredHeight: 20
            Layout.alignment: Qt.AlignTop
            color: tokens.contentOnErrorContainer
        }
        Label {
            text: banner.text
            color: tokens.contentOnErrorContainer
            font.pixelSize: 14
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }
    }
}
