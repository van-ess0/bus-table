import QtQuick
import QtQuick.Controls

// A round 48 point button with one icon, for the bars and for rows.
ToolButton {
    id: button

    property string kind: "info"
    property real iconSize: 24
    property color iconColor: tokens.text

    implicitWidth: 48
    implicitHeight: 48
    padding: 0
    Tokens { id: tokens }

    contentItem: Item {
        SymbolIcon {
            anchors.centerIn: parent
            kind: button.kind
            width: button.iconSize
            height: button.iconSize
            color: button.enabled ? button.iconColor : Qt.alpha(button.iconColor, 0.38)
        }
    }
    background: Rectangle {
        anchors.centerIn: parent
        width: 40
        height: 40
        radius: 20
        color: button.down ? tokens.pressed : "transparent"
    }
}
