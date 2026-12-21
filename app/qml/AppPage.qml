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
    // The colors of the iOS design.
    readonly property IosTokens ios: IosTokens { }
    // Reading pages sit on white, lists of cells on the grouped grey.
    property bool plainBackground: false
    // A large title that scrolls away with `scroller`, the page's list, and
    // settles in the bar. Lists leave room for it: topMargin of
    // clearTop + largeTitleHeight + 8.
    property bool largeTitle: false
    property Flickable scroller: null
    readonly property real largeTitleHeight: glassy && largeTitle ? 52 : 0
    readonly property real scrollOffset: scroller
        ? scroller.contentY - scroller.originY + scroller.topMargin : 0
    // How much of the bar's frosted band shows: none while the list is at its
    // top, full once it has scrolled under the bar. A page that does not report
    // its scrolling keeps the band.
    readonly property real barShade: !glassy || !scroller ? 1 : Math.max(0, Math.min(1, scrollOffset / 12))
    readonly property color errorColor: glassy ? ios.destructiveText : t.error
    readonly property color bgColor: glassy ? (plainBackground ? ios.bgPlain : ios.bg) : t.bg
    readonly property color surfaceColor: glassy ? ios.surface : t.surface
    readonly property color surfaceVariantColor: glassy ? ios.fill : t.surfaceVariant
    readonly property color dividerColor: glassy ? ios.separator : t.divider
    readonly property color textColor: glassy ? ios.label : t.text
    readonly property color textSecondaryColor: glassy ? ios.labelSecondary : t.textSecondary
    readonly property color textTertiaryColor: glassy ? ios.labelTertiary : t.textTertiary
    readonly property color primaryColor: glassy ? ios.tint : t.primary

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
        // The back icon has 16 of padding of its own; the bar sits 16 from the edge.
        anchors.leftMargin: page.glassy ? 4 : 0
        Item {
            visible: page.StackView.index > 0 && page.glassy
            Layout.preferredWidth: 44
            Layout.preferredHeight: 44
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Back")
            Accessible.onPressAction: page.StackView.view.pop()
            IosBarCircle { }
            // "chevron" turned round: "back" is an arrow with a shaft.
            SymbolIcon {
                anchors.centerIn: parent
                width: 24
                height: 24
                kind: "chevron"
                rotation: 180
                color: page.ios.tint
            }
            TapHandler { onTapped: page.StackView.view.pop() }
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
            visible: !page.glassy
            text: page.title
            font.pixelSize: 20
            font.weight: page.glassy ? Font.DemiBold : Font.Medium
            color: page.glassy ? palette.windowText : page.textColor
            elide: Text.ElideRight
            leftPadding: page.StackView.index > 0 ? (page.glassy ? 0 : 4) : 16
            Layout.fillWidth: true
        }
        // iOS centers its own title; this keeps the buttons at the right.
        Item { visible: page.glassy; Layout.fillWidth: true }
        Row { id: actionRow }
        Item { Layout.preferredWidth: page.trailingInset + (page.glassy ? 8 : 0) }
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
        Label {
            visible: page.glassy && page.largeTitle
            x: page.ios.groupInset + page.SafeArea.margins.left
            y: page.clearTop + 4 - page.scrollOffset
            width: parent.width - 2 * x
            text: page.title
            font.pixelSize: page.ios.largeTitle
            font.weight: Font.Bold
            color: page.ios.label
            elide: Text.ElideRight
            Accessible.role: Accessible.Heading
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
        opacity: page.barShade
        z: 1
    }
    // The bar's content stays whole while the band behind it fades in.
    Item {
        width: parent.width
        height: glassBar.height
        visible: page.glassy
        z: 2
        Item {
            id: glassSlot
            anchors {
                fill: parent
                topMargin: page.SafeArea.margins.top
                leftMargin: page.SafeArea.margins.left
                rightMargin: page.SafeArea.margins.right
            }
            // The title of a pushed or small page, centered in the bar and clear of
            // the buttons. A page with a large title shows it once that has scrolled away.
            Label {
                visible: page.glassy
                anchors.centerIn: parent
                width: Math.min(implicitWidth, parent.width - 2 * 96)
                text: page.title
                font.pixelSize: page.ios.headline
                font.weight: Font.DemiBold
                color: page.ios.label
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
                opacity: page.largeTitle ? Math.max(0, Math.min(1, (page.scrollOffset - 24) / 16)) : 1
                Accessible.ignored: true
            }
        }
    }
}
