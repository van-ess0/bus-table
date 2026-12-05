import QtQuick 2.6
import Sailfish.Silica 1.0
import "../../../core/registry.js" as Registry
import "../../../core/store.js" as Store
import "../../../core/transit.js" as Transit

// Chooses the favorite cities, which are the ones offered when adding a stop.
Page {
    id: page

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

    function ready(id) {
        return Transit.missingSettings(id, Store.settings(id)).length === 0
    }

    function setUp(id) {
        pageStack.push(Qt.resolvedUrl("CitySettingsPage.qml"), { providerId: id })
    }

    function toggle(id) {
        var wanted = favorites.indexOf(id) === -1
        Store.setFavorite(id, wanted)
        favorites = Store.favorites()
        if (wanted && !ready(id))
            setUp(id)
    }

    // Coming back from the account page keeps the list and its position.
    onStatusChanged: {
        if (status === PageStatus.Activating) {
            if (cities.length === 0)
                reload()
            else
                visit++
        }
    }

    SilicaListView {
        anchors.fill: parent
        model: page.cities

        header: Column {
            width: parent.width
            PageHeader { title: qsTr("Cities") }
            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryHighlightColor
                text: qsTr("Tap your favorite cities. Only they are listed when you add a stop; with none chosen, all are.")
            }
        }

        delegate: ListItem {
            id: item
            readonly property bool favorite: page.favorites.indexOf(modelData.id) !== -1
            readonly property bool configurable: modelData.configFields.length > 0
            contentHeight: Theme.itemSizeMedium
            onClicked: page.toggle(modelData.id)
            // Long press: change the account.
            menu: configurable ? accountMenu : null

            Component {
                id: accountMenu
                ContextMenu {
                    MenuItem {
                        text: qsTr("Account")
                        onClicked: page.setUp(modelData.id)
                    }
                }
            }

            Image {
                id: star
                x: Theme.horizontalPageMargin
                y: (Theme.itemSizeMedium - height) / 2
                source: "image://theme/icon-m-favorite" + (item.favorite ? "-selected" : "")
                        + (item.highlighted ? "?" + Theme.highlightColor : "")
            }

            Column {
                anchors.left: star.right
                anchors.leftMargin: Theme.paddingMedium
                y: (Theme.itemSizeMedium - height) / 2
                width: parent.width - x - Theme.horizontalPageMargin
                Label {
                    width: parent.width
                    truncationMode: TruncationMode.Fade
                    color: item.highlighted ? Theme.highlightColor : Theme.primaryColor
                    text: modelData.name
                }
                Label {
                    width: parent.width
                    truncationMode: TruncationMode.Fade
                    visible: item.configurable
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: item.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                    text: page.visit > 0 && page.ready(modelData.id)
                          ? qsTr("Account saved. Hold to change it") : qsTr("Needs an account")
                }
            }
        }

        VerticalScrollDecorator { }
    }
}
