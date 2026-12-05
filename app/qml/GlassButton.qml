import QtQuick
import QtQuick.Controls

// A round button of glass, floating over a list.
GlassSurface {
    id: button

    property string text
    property string accessibleName
    signal clicked

    width: 60
    height: 60
    radius: width / 2

    Label {
        anchors.centerIn: parent
        text: button.text
        color: "#007aff"
        font.pixelSize: 32
        font.weight: Font.Light
    }

    TapHandler { onTapped: button.clicked() }

    Accessible.role: Accessible.Button
    Accessible.name: button.accessibleName
    Accessible.onPressAction: button.clicked()
}
