pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../core/registry.js" as Registry
import "../../core/store.js" as Store
import "../../core/transit.js" as Transit

// Chooses the favorite cities, which are the ones offered when adding a stop.
AppPage {
    id: page
    title: qsTr("Cities")

    property var cities: []
    property var favorites: []
    // Counts the visits, so that the account state is read again.
    property int visit: 0

    // The order only changes between visits, so that a tapped city stays put.
    function reload() {
        cities = Store.favoritesFirst(Registry.all())
        favorites = Store.favorites()
        visit++
    }

    function setUp(id) {
        page.StackView.view.push(Qt.resolvedUrl("CitySettingsPage.qml"), { providerId: id })
    }

    StackView.onActivating: reload()
    Component.onCompleted: reload()

    pageContent: ListView {
        anchors.fill: parent
        clip: !page.glassy
        topMargin: page.clearTop
        bottomMargin: page.clearBottom
        model: page.cities
        header: Label {
            width: ListView.view.width
            padding: 16
            wrapMode: Text.Wrap
            opacity: 0.7
            text: qsTr("Tap your favorite cities. Only they are listed when you add a stop; with none chosen, all are.")
        }
        delegate: ItemDelegate {
            id: row
            required property var modelData
            readonly property bool favorite: page.favorites.indexOf(modelData.id) !== -1
            readonly property bool configurable: modelData.configFields.length > 0
            readonly property bool ready: page.visit > 0
                && Transit.missingSettings(modelData.id, Store.settings(modelData.id)).length === 0
            width: ListView.view.width
            Accessible.checkable: true
            Accessible.checked: favorite
            onClicked: {
                const wanted = !favorite
                Store.setFavorite(modelData.id, wanted)
                page.favorites = Store.favorites()
                if (wanted && !ready)
                    page.setUp(modelData.id)
            }
            contentItem: RowLayout {
                spacing: 16
                Label {
                    text: row.favorite ? "\u2605" : "\u2606"
                    font.pixelSize: 24
                    opacity: row.favorite ? 1 : 0.5
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    Label {
                        text: row.modelData.name
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Label {
                        visible: row.configurable
                        text: row.ready ? qsTr("Account saved") : qsTr("Needs an account")
                        font.pixelSize: 12
                        opacity: 0.6
                    }
                }
                ToolButton {
                    visible: row.configurable
                    text: qsTr("Account")
                    onClicked: page.setUp(row.modelData.id)
                }
            }
        }
    }
}
