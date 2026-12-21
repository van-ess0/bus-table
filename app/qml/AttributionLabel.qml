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
    readonly property bool ios: Qt.platform.os === "ios"
    Tokens { id: tokens }
    IosTokens { id: iosTokens }

    text: (driver ? driver.info.attribution : "") + suffix
    textFormat: Text.PlainText
    wrapMode: Text.Wrap
    color: ios ? (link ? iosTokens.tint : iosTokens.labelSecondary)
               : (link ? tokens.primary : tokens.textTertiary)
    font.pixelSize: 12
    font.underline: link !== ""
    padding: 8
    topPadding: 14
    bottomPadding: 14
    horizontalAlignment: Text.AlignHCenter

    TapHandler {
        enabled: label.link !== ""
        onTapped: Qt.openUrlExternally(label.link)
    }
}
