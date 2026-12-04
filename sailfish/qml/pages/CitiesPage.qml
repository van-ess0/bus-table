import QtQuick 2.6
import Sailfish.Silica 1.0
import "../../../core/registry.js" as Registry
import "../../../core/store.js" as Store
import "../../../core/transit.js" as Transit

Page {
    id: page

    // Reassigned on every visit, so the account state is read again.
    property var cities: Registry.all()

    function state(city) {
        if (city.configFields.length === 0)
            return qsTr("No setup needed")
        return Transit.missingSettings(city.id, Store.settings(city.id)).length === 0
               ? qsTr("Account saved. Tap to change it") : qsTr("Tap to set up the account")
    }

    onStatusChanged: if (status === PageStatus.Activating) cities = Registry.all()

    SilicaListView {
        anchors.fill: parent
        model: page.cities
        header: PageHeader { title: qsTr("Cities") }

        delegate: ListItem {
            id: item
            contentHeight: Theme.itemSizeMedium
            enabled: modelData.configFields.length > 0
            onClicked: pageStack.push(Qt.resolvedUrl("CitySettingsPage.qml"), { providerId: modelData.id })

            Column {
                anchors.verticalCenter: parent.verticalCenter
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                Label {
                    width: parent.width
                    truncationMode: TruncationMode.Fade
                    color: item.highlighted ? Theme.highlightColor : Theme.primaryColor
                    text: modelData.name
                }
                Label {
                    width: parent.width
                    truncationMode: TruncationMode.Fade
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: item.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                    text: page.state(modelData)
                }
            }
        }

        VerticalScrollDecorator { }
    }
}
