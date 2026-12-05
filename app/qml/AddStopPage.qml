pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../core"
import "../../core/store.js" as Store
import "../../core/registry.js" as Registry
import "../../core/transit.js" as Transit

AppPage {
    id: page
    title: qsTr("Add stop")

    // The favorite cities, or all of them while none is chosen.
    readonly property var cities: Store.offeredCities(Registry.all())
    readonly property var city: cities[cityBox.currentIndex]
    property var results: []
    property string message: ""
    property bool needsSetup: false
    // A stop was picked from the results, and is saved.
    signal added(var stop)

    function refreshSetup() {
        needsSetup = Transit.missingSettings(city.id, Store.settings(city.id)).length > 0
    }

    function search() {
        var query = field.text.trim()
        results = []
        message = ""
        if (needsSetup || (query.length < 2 && !/^\d+$/.test(query))) {
            request.cancel()
            return
        }
        var provider = city.id
        request.start(function (done) {
            return Transit.searchStops(provider, query, Store.settings(provider), done)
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
        added(stop)
    }

    StackView.onActivating: {
        refreshSetup()
        search()
    }
    Component.onCompleted: refreshSetup()

    pageContent: [
        TransitRequest { id: request },
        // Waits for a pause in typing, to stay within the APIs' rate limits.
        Timer { id: debounce; interval: 600; onTriggered: page.search() },
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            anchors.topMargin: 16 + page.clearTop
            anchors.bottomMargin: 16 + page.clearBottom
            ComboBox {
                id: cityBox
                Layout.fillWidth: true
                model: page.cities
                textRole: "name"
                onActivated: {
                    page.refreshSetup()
                    page.search()
                }
            }
            TextField {
                id: field
                Layout.fillWidth: true
                visible: !page.needsSetup
                placeholderText: page.city.searchHint
                inputMethodHints: Qt.ImhNoPredictiveText
                onTextChanged: debounce.restart()
                onAccepted: { debounce.stop(); page.search() }
            }
            Button {
                visible: page.needsSetup
                text: qsTr("Set up %1").arg(page.city.name)
                highlighted: true
                onClicked: page.StackView.view.push(Qt.resolvedUrl("CitySettingsPage.qml"), { providerId: page.city.id })
            }
            BusyIndicator {
                running: request.busy
                visible: running
                Layout.alignment: Qt.AlignHCenter
            }
            Label {
                text: page.message
                visible: text !== ""
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: page.results
                delegate: ItemDelegate {
                    required property var modelData
                    width: ListView.view.width
                    text: modelData.name + (modelData.detail ? "\n" + modelData.detail : "")
                    onClicked: page.add(modelData)
                }
            }
            AttributionLabel {
                providerId: page.city.id
                Layout.fillWidth: true
            }
        }
    ]
}
