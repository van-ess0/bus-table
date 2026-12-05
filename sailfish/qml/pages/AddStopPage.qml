import QtQuick 2.6
import Sailfish.Silica 1.0
import "../../../core"
import "../components"
import "../../../core/store.js" as Store
import "../../../core/registry.js" as Registry
import "../../../core/transit.js" as Transit

Page {
    id: page

    // The favorite cities, or all of them while none is chosen.
    readonly property var cities: Store.offeredCities(Registry.all())
    property int cityIndex: 0
    readonly property var city: cities[cityIndex]
    property string query: ""
    property var results: []
    property string message: ""
    property bool needsSetup: false

    function refreshSetup() {
        needsSetup = Transit.missingSettings(city.id, Store.settings(city.id)).length > 0
    }

    function search() {
        var wanted = query.trim()
        results = []
        message = ""
        if (needsSetup || (wanted.length < 2 && !/^\d+$/.test(wanted))) {
            request.cancel()
            return
        }
        var provider = city.id
        request.start(function (done) {
            return Transit.searchStops(provider, wanted, Store.settings(provider), done)
        }, function (error, stops) {
            page.results = stops
            page.message = error ? error.message : (stops.length ? "" : qsTr("No stops found"))
        })
    }

    function add(found) {
        var stop = { provider: city.id, id: found.id, name: found.name, lines: [] }
        var saved = Store.stops()
        var existing = Store.indexOfStop(saved, stop.provider, stop.id)
        if (existing === -1)
            Store.saveStop(stop)
        else
            stop = saved[existing]
        pageStack.replace(Qt.resolvedUrl("TimetablePage.qml"), { stop: stop })
    }

    onStatusChanged: {
        if (status === PageStatus.Activating) {
            refreshSetup()
            search()
        }
    }
    Component.onCompleted: refreshSetup()

    TransitRequest { id: request }
    // Waits for a pause in typing, to stay within the APIs' rate limits.
    Timer { id: debounce; interval: 600; onTriggered: page.search() }

    SilicaListView {
        anchors.fill: parent
        model: page.results
        // Otherwise a new result list takes the focus from the search field.
        currentIndex: -1

        header: Column {
            width: parent.width

            PageHeader { title: qsTr("Add stop") }

            ComboBox {
                label: qsTr("City")
                currentIndex: page.cityIndex
                menu: ContextMenu {
                    Repeater {
                        model: page.cities
                        MenuItem { text: modelData.name }
                    }
                }
                onCurrentIndexChanged: {
                    if (currentIndex !== page.cityIndex) {
                        page.cityIndex = currentIndex
                        page.refreshSetup()
                        page.search()
                    }
                }
            }

            SearchField {
                width: parent.width
                visible: !page.needsSetup
                placeholderText: page.city.searchHint
                inputMethodHints: Qt.ImhNoPredictiveText
                onTextChanged: {
                    page.query = text
                    debounce.restart()
                }
                EnterKey.iconSource: "image://theme/icon-m-enter-close"
                EnterKey.onClicked: {
                    focus = false
                    debounce.stop()
                    page.search()
                }
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: page.needsSetup
                text: qsTr("Set up account")
                onClicked: pageStack.push(Qt.resolvedUrl("CitySettingsPage.qml"), { providerId: page.city.id })
            }

            BusyIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                size: BusyIndicatorSize.Medium
                running: request.busy
                visible: running
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                visible: text !== ""
                wrapMode: Text.Wrap
                color: Theme.highlightColor
                text: page.message
            }
        }

        delegate: ListItem {
            id: item
            contentHeight: Theme.itemSizeMedium
            onClicked: page.add(modelData)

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
                    visible: text !== ""
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: item.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                    text: modelData.detail
                }
            }
        }

        footer: Attribution {
            width: parent.width
            providerId: page.city.id
        }

        VerticalScrollDecorator { }
    }
}
