import QtQuick
import QtQuick.Effects

// A frosted pane in the manner of iOS glass: it blurs what is behind it and
// adds a light tint and a bright edge.
Item {
    id: glass

    // The item whose picture is blurred: the content behind the pane. The pane
    // must not be inside it.
    required property Item backdrop
    property real radius: 0
    // A bar spanning the screen has a line along its lower edge, not an outline.
    property bool hairline: false
    readonly property bool dark: Application.styleHints.colorScheme === Qt.Dark

    ShaderEffectSource {
        id: snapshot
        sourceItem: glass.backdrop
        sourceRect: {
            // Read so that the picture follows the pane.
            const unused = glass.x + glass.y + glass.width + glass.height
            const at = glass.mapToItem(glass.backdrop, 0, 0)
            return Qt.rect(at.x, at.y, glass.width, glass.height)
        }
        // Hidden by being clear, not by `visible`: a pane that is not visible is
        // not drawn, and the effect would have nothing to blur.
        opacity: 0.01
        live: true
    }

    // The outline of the pane, as a picture that cuts the blur to shape.
    Rectangle {
        id: shape
        anchors.fill: parent
        radius: glass.radius
    }
    ShaderEffectSource {
        id: outline
        sourceItem: shape
        hideSource: true
        opacity: 0.01
    }

    MultiEffect {
        anchors.fill: parent
        source: snapshot
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 48
        blur: 1.0
        saturation: 0.35
        maskEnabled: glass.radius > 0
        maskSource: outline
    }

    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: glass.dark ? Qt.rgba(0.1, 0.1, 0.12, 0.42) : Qt.rgba(1, 1, 1, 0.72)
    }

    Rectangle {
        visible: !glass.hairline
        anchors.fill: parent
        radius: glass.radius
        color: "transparent"
        border.width: 1
        // White on the light grey of the page would be invisible.
        border.color: glass.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.10)
    }

    Rectangle {
        visible: glass.hairline
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 1
        color: glass.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.12)
    }
}
