import QtQuick
import QtQuick.Controls
import "../../core/registry.js" as Registry

// Who the data comes from, as its license asks; opens their site when tapped.
Label {
    id: label
    property string providerId
    property string suffix: ""
    readonly property var driver: Registry.get(providerId)
    readonly property string link: driver && driver.info.attributionUrl ? driver.info.attributionUrl : ""

    text: (driver ? driver.info.attribution : "") + suffix
    textFormat: Text.PlainText
    wrapMode: Text.Wrap
    opacity: link ? 0.7 : 0.5
    font.pixelSize: 11
    font.underline: link !== ""
    padding: 8
    horizontalAlignment: Text.AlignHCenter

    TapHandler {
        enabled: label.link !== ""
        onTapped: Qt.openUrlExternally(label.link)
    }
}
