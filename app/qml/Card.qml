import QtQuick

// A rounded surface that groups rows or text: a hairline edge in the light
// theme, none in the dark one, where the surface is already lighter than the page.
Rectangle {
    required property AppPage host       // supplies the colour tokens

    radius: 12
    color: host.surfaceColor
    border.width: host.t.dark ? 0 : 1
    border.color: host.dividerColor
}
