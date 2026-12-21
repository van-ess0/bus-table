import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// A tappable row of a card: optional leading icon, title, optional detail, trailing icon.
ItemDelegate {
    id: row
    required property AppPage host       // supplies the colour tokens
    property string title
    property string detail
    property string leadingKind          // SymbolIcon kind, "" for none
    property string trailingKind: "chevron"
    property bool showDivider: true      // line under the row
    implicitHeight: Math.max(detail !== "" ? 64 : 56, contentItem.implicitHeight)
    leftPadding: 16
    rightPadding: 16
    topPadding: 0
    bottomPadding: 0
    Accessible.role: Accessible.Button
    Accessible.name: title

    background: Rectangle {
        color: row.down ? Qt.tint(row.host.surfaceColor, row.host.t.pressed)
             : row.visualFocus ? Qt.tint(row.host.surfaceColor, Qt.alpha(row.host.textColor, 0.06))
             : row.host.surfaceColor
        Behavior on color {
            enabled: !row.down
            ColorAnimation { duration: 100 }
        }
        Rectangle {
            visible: row.showDivider
            x: row.leadingKind !== "" ? 72 : 16
            width: parent.width - x
            height: 1
            anchors.bottom: parent.bottom
            color: row.host.dividerColor
        }
    }
    contentItem: RowLayout {
        spacing: 16
        Rectangle {
            visible: row.leadingKind !== ""
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40
            radius: 20
            color: row.host.t.primaryContainer
            SymbolIcon {
                anchors.centerIn: parent
                width: 24
                height: 24
                kind: row.leadingKind
                color: row.host.t.contentOnPrimaryContainer
            }
        }
        ColumnLayout {
            spacing: 2
            Layout.fillWidth: true
            Label {
                text: row.title
                font.pixelSize: 16
                font.weight: Font.Medium
                color: row.host.textColor
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            Label {
                visible: row.detail !== ""
                text: row.detail
                font.pixelSize: 14
                color: row.host.textSecondaryColor
                elide: Text.ElideMiddle
                Layout.fillWidth: true
            }
        }
        SymbolIcon {
            Layout.preferredWidth: 20
            Layout.preferredHeight: 20
            kind: row.trailingKind
            color: row.host.textTertiaryColor
        }
    }
}
