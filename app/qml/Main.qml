import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import "../../core/store.js" as Store

ApplicationWindow {
    id: window
    width: 400
    height: 800
    visible: true
    title: "Bus Table"
    Material.theme: Material.System
    Material.accent: Material.Teal

    // Handed over before any page asks for an account, and shared with the home
    // screen widgets. Set by main.cpp.
    // qmllint disable unqualified
    readonly property bool accountsReady: {
        Store.useVault(secureVault)
        Store.shareWithWidgets()
        return true
    }
    // qmllint enable unqualified

    StackView {
        id: stack
        anchors.fill: parent
        focus: true
        initialItem: StopsPage {}

        // Android's back button and gesture arrive as a key. Left unaccepted
        // (on the first page) the system leaves the app.
        Keys.onPressed: (event) => event.accepted = event.key === Qt.Key_Back && depth > 1
        Keys.onReleased: (event) => {
            if (event.key === Qt.Key_Back && depth > 1) {
                event.accepted = true
                pop()
            }
        }
    }
}
