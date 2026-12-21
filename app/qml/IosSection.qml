import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// An inset grouped section of iOS: a header, a rounded surface of rows, a footer.
// Rows (IosRow or any item) are direct children; a Repeater is fine too. The
// parent gives the width.
Item {
    id: section

    property string header
    property string footer
    default property alias rows: rowColumn.data

    IosTokens { id: tk }

    implicitHeight: stack.implicitHeight
    implicitWidth: 320

    // A column of at most contentMaxWidth, groupInset from both edges.
    ColumnLayout {
        id: stack
        x: Math.max(tk.groupInset, (section.width - tk.contentMaxWidth) / 2)
        width: Math.min(section.width - 2 * tk.groupInset, tk.contentMaxWidth)
        spacing: 0

        Label {
            visible: section.header !== ""
            text: section.header.toUpperCase()
            font.pixelSize: tk.footnote
            color: tk.labelSecondary
            wrapMode: Text.Wrap
            Layout.fillWidth: true
            Layout.leftMargin: 16
            Layout.bottomMargin: 6
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: rowColumn.implicitHeight
            radius: tk.groupRadius
            color: tk.surface
            // The rows round their own corners; clip only trims any overhang.
            clip: true
            Column {
                id: rowColumn
                width: parent.width
            }
        }
        Label {
            visible: section.footer !== ""
            text: section.footer
            font.pixelSize: tk.footnote
            color: tk.labelSecondary
            wrapMode: Text.Wrap
            Layout.fillWidth: true
            Layout.leftMargin: 16
            Layout.rightMargin: 16
            Layout.topMargin: 8
        }
    }
}
