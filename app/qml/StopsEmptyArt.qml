pragma ComponentBehavior: Bound

import QtQuick

// A tram under a wire beside a stop sign, for the empty states. Plain shapes in
// the colors of the design, so it reads on both themes. 176 by 128 at artScale 1.
Item {
    id: art

    property real artScale: 1
    implicitWidth: 176 * artScale
    implicitHeight: 128 * artScale
    width: implicitWidth
    height: implicitHeight
    Accessible.ignored: true

    Tokens { id: tokens }

    Item {
        width: 176
        height: 128
        scale: art.artScale
        transformOrigin: Item.TopLeft

        // Ground
        Rectangle { y: 120; width: 176; height: 2; color: tokens.divider }
        // Wire and pantograph
        Rectangle { y: 36; width: 120; height: 2; color: tokens.textTertiary }
        Rectangle { x: 59; y: 36; width: 2; height: 16; color: tokens.textSecondary }
        Rectangle { x: 49; y: 35; width: 22; height: 2; color: tokens.textSecondary }
        // Tram
        Rectangle { x: 8; y: 52; width: 104; height: 56; radius: 14; color: tokens.primaryContainer }
        Repeater {
            model: [20, 50, 80]
            Rectangle {
                id: window
                required property int modelData
                x: window.modelData
                y: 62
                width: 22
                height: 20
                radius: 5
                color: tokens.surface
            }
        }
        Rectangle { x: 8; y: 92; width: 104; height: 4; color: tokens.primary }
        Rectangle { x: 24; y: 104; width: 14; height: 14; radius: 7; color: tokens.textSecondary }
        Rectangle { x: 78; y: 104; width: 14; height: 14; radius: 7; color: tokens.textSecondary }
        // Stop sign
        Rectangle { x: 140; y: 24; width: 4; height: 96; radius: 2; color: tokens.textSecondary }
        Rectangle { x: 122; y: 4; width: 40; height: 40; radius: 20; color: tokens.primary }
        Rectangle { x: 141; y: 12; width: 2; height: 12; radius: 1; color: tokens.contentOnPrimary }
        Rectangle { x: 141; y: 23; width: 9; height: 2; radius: 1; color: tokens.contentOnPrimary }
    }
}
