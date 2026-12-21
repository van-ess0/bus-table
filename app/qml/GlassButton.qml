import QtQuick

// A round button of glass, floating over a list: a symbol, 56 across.
GlassSurface {
    id: button

    property string kind: "add"
    property string accessibleName
    signal clicked

    width: 56
    height: 56
    radius: width / 2

    IosTokens { id: tk }

    // The glass has no depth of its own on a pale page: a soft shadow below it.
    Rectangle {
        z: -1
        anchors.fill: parent
        anchors.topMargin: 3
        anchors.bottomMargin: -3
        radius: parent.radius
        color: Qt.rgba(0, 0, 0, tk.dark ? 0.5 : 0.14)
    }

    SymbolIcon {
        anchors.centerIn: parent
        width: 26
        height: 26
        kind: button.kind
        color: tk.tint
        opacity: tap.pressed ? 0.7 : 1
    }

    TapHandler { id: tap; onTapped: button.clicked() }

    Accessible.role: Accessible.Button
    Accessible.name: button.accessibleName
    Accessible.onPressAction: button.clicked()
}
