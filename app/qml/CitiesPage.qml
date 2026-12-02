pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import "../../core/registry.js" as Registry
import "../../core/store.js" as Store
import "../../core/transit.js" as Transit

AppPage {
    id: page
    title: qsTr("Cities")

    // Reassigned on every visit, so the account state is read again.
    property var cities: Registry.all()
    StackView.onActivating: cities = Registry.all()

    pageContent: ListView {
        anchors.fill: parent
        model: page.cities
        delegate: ItemDelegate {
            required property var modelData
            readonly property bool configurable: modelData.configFields.length > 0
            readonly property bool ready: Transit.missingSettings(modelData.id, Store.settings(modelData.id)).length === 0
            width: ListView.view.width
            text: modelData.name + "\n" + (!configurable ? qsTr("No setup needed")
                  : ready ? qsTr("Account saved. Tap to change it") : qsTr("Tap to set up the account"))
            onClicked: if (configurable)
                page.StackView.view.push(Qt.resolvedUrl("CitySettingsPage.qml"), { providerId: modelData.id })
        }
    }
}
