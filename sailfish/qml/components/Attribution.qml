import QtQuick 2.6
import Sailfish.Silica 1.0
import "../../../core/registry.js" as Registry

// Who the data comes from, as its license asks; opens their site when tapped.
MouseArea {
    id: area

    property string providerId
    property string suffix: ""
    readonly property var driver: Registry.get(providerId)
    readonly property string link: driver && driver.info.attributionUrl ? driver.info.attributionUrl : ""

    height: label.implicitHeight + 2 * Theme.paddingMedium
    enabled: link !== ""
    onClicked: Qt.openUrlExternally(link)

    Label {
        id: label
        anchors.verticalCenter: parent.verticalCenter
        x: Theme.horizontalPageMargin
        width: parent.width - 2 * x
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        font.pixelSize: Theme.fontSizeTiny
        font.underline: area.link !== ""
        color: area.pressed ? Theme.highlightColor : Theme.secondaryColor
        text: area.driver ? area.driver.info.attribution + area.suffix : ""
    }
}
