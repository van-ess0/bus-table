import QtQuick

// The colors, metrics and type scale of the iOS design, light and dark. A plain
// object like Tokens.qml: every component that needs one makes its own, pages
// reach one through AppPage.ios. Nothing else on iOS names a color.
QtObject {
    readonly property bool dark: Application.styleHints.colorScheme === Qt.ColorScheme.Dark

    // Surfaces.
    readonly property color bg: dark ? "#000000" : "#F2F2F7"            // systemGroupedBackground
    readonly property color bgPlain: dark ? "#000000" : "#FFFFFF"       // reading pages, timetable
    readonly property color surface: dark ? "#1C1C1E" : "#FFFFFF"       // grouped cell
    readonly property color rowPressed: dark ? "#2C2C2E" : "#D1D1D6"
    readonly property color separator: dark ? Qt.rgba(84 / 255, 84 / 255, 88 / 255, 0.60)
                                            : Qt.rgba(60 / 255, 60 / 255, 67 / 255, 0.29)
    readonly property color fill: dark ? Qt.rgba(120 / 255, 120 / 255, 128 / 255, 0.36)
                                       : Qt.rgba(120 / 255, 120 / 255, 128 / 255, 0.12)   // field, chip
    readonly property color scrim: Qt.rgba(0, 0, 0, 0.4)

    // Text. Secondary reaches 4.5:1 on a cell; tertiary is for icons and
    // placeholders, never for text that has to be read.
    readonly property color label: dark ? "#FFFFFF" : "#000000"
    readonly property color labelSecondary: dark ? Qt.rgba(235 / 255, 235 / 255, 245 / 255, 0.60)
                                                 : Qt.rgba(60 / 255, 60 / 255, 67 / 255, 0.60)
    readonly property color labelTertiary: dark ? Qt.rgba(235 / 255, 235 / 255, 245 / 255, 0.30)
                                                : Qt.rgba(60 / 255, 60 / 255, 67 / 255, 0.30)
    readonly property color chevron: dark ? "#5A5A5E" : "#C4C4C7"

    // Accents.
    readonly property color tint: dark ? "#0A84FF" : "#007AFF"
    readonly property color tintSoft: dark ? Qt.rgba(10 / 255, 132 / 255, 255 / 255, 0.24)
                                           : Qt.rgba(0, 122 / 255, 1, 0.12)
    readonly property color contentOnTint: "#FFFFFF"
    readonly property color destructive: dark ? "#FF453A" : "#FF3B30"      // fills
    readonly property color destructiveText: dark ? "#FF6961" : "#D70015"  // text and icons
    readonly property color destructiveSoft: dark ? Qt.rgba(1, 69 / 255, 58 / 255, 0.22)
                                                  : Qt.rgba(1, 59 / 255, 48 / 255, 0.12)
    readonly property color star: dark ? "#FFD60A" : "#FFCC00"
    readonly property color green: dark ? "#30D158" : "#248A3D"            // text
    readonly property color toast: dark ? "#3A3A3C" : "#2C2C2E"
    readonly property color toastAction: "#6CB4FF"

    // Shape: change here only.
    readonly property real groupRadius: 20      // grouped cells are large-radius
    readonly property real groupInset: 16       // page margin left and right of a section
    readonly property real rowMinHeight: 44
    readonly property real contentMaxWidth: 640 // iPad and landscape column

    // Type scale; pixelSize is points in Qt Quick on iOS. Weights via Font.*.
    readonly property int largeTitle: 34        // Bold
    readonly property int title2: 22            // DemiBold
    readonly property int headline: 17          // DemiBold: bar title, primary button
    readonly property int body: 17              // row title, field
    readonly property int subheadline: 15       // row subtitle
    readonly property int footnote: 13          // section header and footer
    readonly property int caption: 12
}
