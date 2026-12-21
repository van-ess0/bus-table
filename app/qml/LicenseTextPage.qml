pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

// The text of one license, opened from LicensesPage.
AppPage {
    id: page
    property string body
    plainBackground: true

    // The files are wrapped for editors. Keep paragraph breaks, let the page wrap.
    function flowing(source) {
        return source.split("\n\n").map(paragraph => {
            return paragraph.replace(/^#+ /, "").replace(/\n(?!- )/g, " ")
        }).join("\n\n")
    }

    pageContent: Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: width
        contentHeight: text.y + text.implicitHeight + 24 + page.clearBottom
        clip: !page.glassy
        boundsBehavior: page.glassy ? Flickable.DragAndOvershootBounds : Flickable.StopAtBounds

        ScrollBar.vertical: ScrollBar {
            id: bar
            visible: !page.glassy
            policy: ScrollBar.AlwaysOn
            interactive: true
            minimumSize: 0.06
            rightPadding: 4
            implicitWidth: 20
            background: null
            contentItem: Rectangle {
                implicitWidth: 4
                radius: 2
                color: page.t.outline
                opacity: bar.pressed || bar.active ? 1 : 0.5
            }
        }

        // A Label, not a TextEdit: TextEdit has no line height in Qt 6, and 1.5 is
        // what makes the long legal text readable.
        Label {
            id: text
            readonly property real margin: page.glassy ? 16 : 20
            x: page.glassy ? 20 : (flick.width - width) / 2
            y: 16 + page.clearTop
            width: page.glassy ? flick.width - 40 : Math.min(flick.width - 2 * margin, 640)
            text: page.flowing(page.body)
            textFormat: Text.PlainText
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            font.pixelSize: page.glassy ? page.ios.subheadline : 15
            lineHeight: page.glassy ? 1.3 : 1.5
            lineHeightMode: Text.ProportionalHeight
            color: page.textColor
        }
    }
}
