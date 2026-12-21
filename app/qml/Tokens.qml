import QtQuick

// The colors of the Android design, light and dark. A plain object, not a
// singleton: the QML files are embedded without a module. Every page reaches one
// through AppPage.t; the shared components make their own.
QtObject {
    readonly property bool dark: Application.styleHints.colorScheme === Qt.ColorScheme.Dark

    readonly property color bg: dark ? "#0F1413" : "#F4F8F7"
    readonly property color surface: dark ? "#182020" : "#FFFFFF"
    readonly property color surfaceVariant: dark ? "#243030" : "#E6EFED"
    readonly property color divider: dark ? "#2A3533" : "#D5E0DD"
    readonly property color outline: dark ? "#5C6C69" : "#7A8A87"
    readonly property color text: dark ? "#E3EAE8" : "#14201E"
    readonly property color textSecondary: dark ? "#A9B8B5" : "#4A5A57"
    readonly property color textTertiary: dark ? "#8E9D9A" : "#5F6F6C"
    readonly property color primary: dark ? "#4DB6AC" : "#00796B"
    readonly property color contentOnPrimary: dark ? "#00201C" : "#FFFFFF"
    readonly property color primaryContainer: dark ? "#00443D" : "#CDEBE6"
    readonly property color contentOnPrimaryContainer: dark ? "#B2DFDB" : "#00201C"
    readonly property color error: dark ? "#FF8A80" : "#B3261E"
    readonly property color errorContainer: dark ? "#4A1F1C" : "#FBE4E2"
    readonly property color contentOnErrorContainer: dark ? "#FFD9D5" : "#601410"
    readonly property color scrim: dark ? Qt.rgba(0, 0, 0, 0.56) : Qt.rgba(0, 0, 0, 0.32)
    readonly property color pressed: dark ? Qt.rgba(0.89, 0.92, 0.91, 0.12) : Qt.rgba(0.08, 0.13, 0.12, 0.10)
    readonly property color selected: dark ? "#1F3533" : "#DCEEEB"
    // A tag on a selected row, and the highlighted departure with its tags.
    readonly property color selectedTag: dark ? "#2B4643" : "#C9E3DF"
    readonly property color nextRow: dark ? "#1B2D2B" : "#E4F2EF"
    readonly property color nextTag: dark ? "#26403C" : "#FFFFFF"
    // Snackbars are inverted: light on dark theme and the other way round.
    readonly property color inverseSurface: dark ? "#DDE5E3" : "#2B3231"
    readonly property color inverseOnSurface: dark ? "#1A2220" : "#F2F6F5"
    readonly property color inversePrimary: dark ? "#00796B" : "#80CBC4"
}
