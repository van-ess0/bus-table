pragma ComponentBehavior: Bound
import QtQuick

// A skyline of three buildings, drawn in one colour.
Item {
    id: icon

    property color color: "black"
    implicitWidth: 34
    implicitHeight: 34

    // Foot of the buildings, then each building's left edge, width and height
    // as fractions of the icon.
    readonly property var buildings: [
        { x: 0.04, w: 0.28, h: 0.52 },
        { x: 0.36, w: 0.30, h: 0.86 },
        { x: 0.70, w: 0.26, h: 0.40 }
    ]

    Repeater {
        model: icon.buildings
        Rectangle {
            required property var modelData
            x: modelData.x * icon.width
            width: modelData.w * icon.width
            height: modelData.h * icon.height
            y: icon.height * 0.92 - height
            radius: 2
            color: icon.color
            // Windows, as gaps.
            Grid {
                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 4 }
                columns: 2
                spacing: 3
                Repeater {
                    model: Math.max(0, Math.floor((parent.parent.height - 8) / 7)) * 2
                    Rectangle { width: 2; height: 3; color: Qt.rgba(1, 1, 1, 0.85) }
                }
            }
        }
    }
    Rectangle {
        x: 0; y: icon.height * 0.92
        width: icon.width; height: 2; radius: 1
        color: icon.color
    }
}
