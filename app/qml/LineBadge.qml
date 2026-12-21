import QtQuick
import QtQuick.Controls

// The colored tile with a line number. A fixed 56 x 28, so that the text beside
// it starts at the same place on every row; the number shrinks to fit.
Rectangle {
    id: badge

    property string text
    property color fill: tokens.primary
    // Cancelled lines are dimmed.
    property bool dimmed: false

    implicitWidth: 56
    implicitHeight: 28
    radius: 6
    color: fill
    opacity: dimmed ? 0.5 : 1
    Tokens { id: tokens }

    // A thin light edge keeps dark badges apart from the dark page.
    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.18)
        visible: tokens.dark
    }
    Label {
        anchors.fill: parent
        anchors.margins: 3
        text: badge.text
        color: "white"
        font.pixelSize: 14
        font.bold: true
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 10
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
