import QtQuick 2.6
import Sailfish.Silica 1.0
import "../../../core/transit.js" as Transit

Rectangle {
    property string line
    property string mode

    width: Theme.itemSizeSmall
    height: label.implicitHeight + Theme.paddingSmall
    radius: Theme.paddingSmall
    color: Transit.modeColor(mode)

    Label {
        id: label
        anchors.centerIn: parent
        width: parent.width - Theme.paddingSmall
        horizontalAlignment: Text.AlignHCenter
        fontSizeMode: Text.HorizontalFit
        font.pixelSize: Theme.fontSizeSmall
        font.bold: true
        color: "white"
        text: parent.line
    }
}
