import QtQuick

// The round plate behind an icon in the iOS bar, as in the system's own apps:
// a quiet disc in the cell colour with a fine edge, centred in its button.
Rectangle {
    id: plate
    readonly property IosTokens ios: IosTokens { }
    anchors.centerIn: parent
    width: 38
    height: 38
    radius: width / 2
    color: ios.surface
    border.width: 0.5
    border.color: ios.separator
}
