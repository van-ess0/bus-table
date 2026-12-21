import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// One row of an IosSection (or of a list of such rows): a title, an optional
// subtitle and value, and a chevron or an "open" arrow at the end.
ItemDelegate {
    id: row

    property string title
    property string subtitle
    // Secondary text before the accessory.
    property string value
    // "chevron", "external" or "none".
    property string accessory: "chevron"
    property bool destructive: false
    // A symbol on a colored tile before the text; "" for none.
    property string iconKind
    property color iconColor: tk.tint
    // The corners of the group this row is the top or the bottom of. In a Column
    // they are known; a list sets them from its index.
    property bool first: Positioner.isFirstItem
    property bool last: Positioner.isLastItem

    IosTokens { id: tk }

    width: parent ? parent.width : implicitWidth
    implicitHeight: Math.max(tk.rowMinHeight, contentItem.implicitHeight + 2 * 11)
    leftPadding: 16
    rightPadding: 16
    topPadding: 0
    bottomPadding: 0
    // The title is `title`, so that the row can have a subtitle.
    text: ""
    hoverEnabled: false

    Accessible.role: Accessible.Button
    Accessible.name: subtitle !== "" ? title + ", " + subtitle : title

    background: Rectangle {
        // iOS highlights at once and fades on release.
        // Opaque in every state: a swipe slides this over something else.
        color: row.down ? tk.rowPressed
             : row.highlighted ? Qt.tint(tk.surface, tk.tintSoft) : tk.surface
        topLeftRadius: row.first ? tk.groupRadius : 0
        topRightRadius: row.first ? tk.groupRadius : 0
        bottomLeftRadius: row.last ? tk.groupRadius : 0
        bottomRightRadius: row.last ? tk.groupRadius : 0
        Behavior on color { ColorAnimation { duration: row.down ? 0 : 100 } }
        Rectangle {
            visible: !row.last
            x: row.iconKind !== "" ? 62 : 16
            width: parent.width - x
            height: Math.max(0.5, 1 / Screen.devicePixelRatio)
            anchors.bottom: parent.bottom
            color: tk.separator
        }
    }

    contentItem: RowLayout {
        spacing: 12
        Rectangle {
            visible: row.iconKind !== ""
            Layout.preferredWidth: 30
            Layout.preferredHeight: 30
            radius: 7
            color: row.iconColor
            SymbolIcon {
                anchors.centerIn: parent
                width: 20
                height: 20
                kind: row.iconKind
                color: tk.contentOnTint
            }
        }
        ColumnLayout {
            spacing: 1
            Layout.fillWidth: true
            Label {
                text: row.title
                Layout.fillWidth: true
                elide: Text.ElideRight
                font.pixelSize: tk.body
                color: row.destructive ? tk.destructiveText : tk.label
                Accessible.ignored: true
            }
            Label {
                visible: row.subtitle !== ""
                text: row.subtitle
                Layout.fillWidth: true
                elide: Text.ElideMiddle
                font.pixelSize: tk.subheadline
                color: tk.labelSecondary
                Accessible.ignored: true
            }
        }
        Label {
            visible: row.value !== ""
            text: row.value
            font.pixelSize: tk.body
            color: tk.labelSecondary
        }
        SymbolIcon {
            visible: row.accessory !== "none"
            Layout.preferredWidth: row.accessory === "chevron" ? 14 : 18
            Layout.preferredHeight: row.accessory === "chevron" ? 14 : 18
            kind: row.accessory === "external" ? "open" : "chevron"
            color: row.accessory === "external" ? tk.labelTertiary : tk.chevron
        }
    }
}
