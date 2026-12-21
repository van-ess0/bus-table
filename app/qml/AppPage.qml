import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// A page with a title bar. On iOS the bar is glass and the content runs beneath
// it, to the edges of the screen; elsewhere it is the style's toolbar above it.
Page {
    id: page
    default property alias actions: actionRow.data
    property alias pageContent: holder.data
    // Floating controls, over the content and outside what the glass blurs.
    property alias overlays: overlayHolder.data
    // Everything of the page, which glass on the page blurs.
    readonly property Item backdrop: stage

    readonly property bool glassy: Qt.platform.os === "ios"
    // Room to keep clear of the bar and of the home indicator, for content that
    // is placed by hand. Lists let their content scroll under the bar instead.
    readonly property real clearTop: glassy ? glassBar.height : 0
    readonly property real clearBottom: SafeArea.margins.bottom
    // Height of the bar without the status area, so that a bar of the window can
    // line up with this one.
    // The same on every page, with buttons in the bar or without: a 44 point
    // icon and the button's padding make the Material bar 56 high.
    readonly property real barContentHeight: glassy ? 44 : 56
    // Room at the right end of the bar that something else covers.
    property real trailingInset: 0
    // The colors of the Android design; iOS keeps those of its style.
    readonly property Tokens t: Tokens { }
    readonly property color errorColor: glassy ? "#ff3b30" : t.error
    readonly property color bgColor: glassy ? palette.window : t.bg
    readonly property color surfaceColor: glassy ? palette.base : t.surface
    readonly property color surfaceVariantColor: glassy ? palette.button : t.surfaceVariant
    readonly property color dividerColor: glassy ? palette.mid : t.divider
    readonly property color textColor: glassy ? palette.text : t.text
    readonly property color textSecondaryColor: glassy ? Qt.alpha(palette.text, 0.7) : t.textSecondary
    readonly property color textTertiaryColor: glassy ? Qt.alpha(palette.text, 0.5) : t.textTertiary
    readonly property color primaryColor: glassy ? palette.highlight : t.primary

    background: Rectangle { color: page.bgColor }

    header: ToolBar {
        id: classicBar
        visible: !page.glassy
        height: page.glassy ? 0 : page.barContentHeight
        background: Rectangle {
            color: page.bgColor
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: page.dividerColor
            }
        }
    }

    // What the bar shows, in whichever bar is used.
    RowLayout {
        parent: page.glassy ? glassSlot : classicBar.contentItem
        anchors.fill: parent
        ToolButton {
            visible: page.StackView.index > 0 && page.glassy
            text: "‹"
            font.pixelSize: 38
            Accessible.name: qsTr("Back")
            onClicked: page.StackView.view.pop()
        }
        IconButton {
            visible: page.StackView.index > 0 && !page.glassy
            kind: "back"
            iconColor: page.textColor
            Layout.leftMargin: 4
            Accessible.name: qsTr("Back")
            onClicked: page.StackView.view.pop()
        }
        Label {
            text: page.title
            font.pixelSize: 20
            font.weight: page.glassy ? Font.DemiBold : Font.Medium
            color: page.glassy ? palette.windowText : page.textColor
            elide: Text.ElideRight
            leftPadding: page.StackView.index > 0 ? (page.glassy ? 0 : 4) : 16
            Layout.fillWidth: true
        }
        Row { id: actionRow }
        Item { Layout.preferredWidth: page.trailingInset }
    }

    // The content, drawn to the edges of the page. This is what the glass blurs.
    Item {
        id: stage
        anchors.fill: parent
        Rectangle { anchors.fill: parent; color: page.bgColor }
        // Beside a status area or a camera at the side, the content keeps clear.
        Item {
            id: holder
            anchors {
                fill: parent
                leftMargin: page.SafeArea.margins.left
                rightMargin: page.SafeArea.margins.right
            }
        }
    }

    Item {
        id: overlayHolder
        anchors {
            fill: parent
            leftMargin: page.SafeArea.margins.left
            rightMargin: page.SafeArea.margins.right
        }
        z: 2
    }

    GlassSurface {
        id: glassBar
        visible: page.glassy
        backdrop: stage
        hairline: true
        width: parent.width
        height: page.SafeArea.margins.top + page.barContentHeight
        z: 1
        Item {
            id: glassSlot
            anchors {
                fill: parent
                topMargin: page.SafeArea.margins.top
                leftMargin: page.SafeArea.margins.left
                rightMargin: page.SafeArea.margins.right
            }
        }
    }
}
