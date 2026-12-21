pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material
import "../../core"
import "../../core/store.js" as Store
import "../../core/registry.js" as Registry
import "../../core/transit.js" as Transit

AppPage {
    id: page
    title: qsTr("Add stop")

    // The favorite cities, or all of them while none is chosen.
    readonly property var cities: Store.offeredCities(Registry.all())
    // The chosen city on Android; iOS has the combo box.
    property int cityIndex: 0
    readonly property var city: cities[glassy ? cityBox.currentIndex : cityIndex]
    property var results: []
    property string message: ""
    property bool failed: false
    // The on-screen keyboard.
    readonly property var keyboard: Qt.inputMethod
    property bool needsSetup: false
    // A stop was picked from the results, and is saved.
    signal added(var stop)

    function refreshSetup() {
        needsSetup = Transit.missingSettings(city.id, Store.settings(city.id)).length > 0
    }

    function search() {
        var query = (glassy ? field.text : searchField.text).trim()
        results = []
        message = ""
        failed = false
        if (needsSetup || (query.length < 2 && !/^\d+$/.test(query))) {
            request.cancel()
            return
        }
        var provider = city.id
        request.start(function (done) {
            return Transit.searchStops(provider, query, Store.settings(provider), done)
        }, function (error, stops) {
            page.results = stops
            page.failed = !!error
            page.message = error ? error.message : (stops.length ? "" : qsTr("No stops found"))
        })
    }

    // The city was picked in the sheet.
    function pickCity(index) {
        if (index === cityIndex)
            return
        cityIndex = index
        refreshSetup()
        search()
        if (!needsSetup)
            searchField.forceActiveFocus()
    }

    // "Berlin · subway, tram" becomes the area and the list of modes. The last
    // part is modes only when it is lower-case words; otherwise it is all text.
    function detailParts(detail) {
        var parts = detail ? detail.split(" · ") : []
        if (parts.length && /^[a-z]+(, [a-z]+)*$/.test(parts[parts.length - 1])) {
            const modes = parts.pop().split(", ")
            return { area: parts.join(" · "), modes: modes }
        }
        return { area: parts.join(" · "), modes: [] }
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
    StackView.onActivated: {
        if (!needsSetup && !glassy)
            searchField.forceActiveFocus()
    }
    Component.onCompleted: refreshSetup()

    // A word of the modes with the color of its line.
    component ModeTags: Flow {
        id: tags
        property var modes: []
        property color ringColor
        property color labelColor
        property color unknownColor
        spacing: 12
        Repeater {
            model: tags.modes
            delegate: Row {
                id: tag
                required property string modelData
                spacing: 4
                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    color: /^(suburban|subway|tram|train|ferry|bus)$/.test(tag.modelData)
                           ? Transit.modeColor(tag.modelData) : tags.unknownColor
                    border.width: tags.ringColor.a > 0 ? 1 : 0
                    border.color: tags.ringColor
                }
                Label {
                    text: tag.modelData
                    font.pixelSize: 12
                    color: tags.labelColor
                    Accessible.ignored: true
                }
            }
        }
    }

    pageContent: [
        TransitRequest { id: request },
        // Waits for a pause in typing, to stay within the APIs' rate limits.
        Timer { id: debounce; interval: 600; onTriggered: page.search() },
        ColumnLayout {
            visible: page.glassy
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
        },
        ColumnLayout {
            visible: !page.glassy
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            anchors.topMargin: 12 + page.clearTop
            anchors.bottomMargin: 8 + page.clearBottom
            spacing: 0

            ItemDelegate {
                id: cityField
                Layout.fillWidth: true
                implicitHeight: 56
                padding: 0
                Accessible.name: qsTr("City") + ", " + page.city.name
                onClicked: {
                    page.keyboard.hide()
                    citySheet.open()
                }
                background: Rectangle {
                    radius: 12
                    color: cityField.down ? Qt.tint(page.surfaceColor, page.t.pressed) : page.surfaceColor
                    border.width: citySheet.visible ? 2 : 1
                    border.color: citySheet.visible ? page.t.primary : page.t.outline
                }
                contentItem: Item {
                    Column {
                        x: 16
                        width: parent.width - 16 - 12 - 24 - 8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Label {
                            width: parent.width
                            text: qsTr("City")
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: page.textSecondaryColor
                        }
                        Label {
                            width: parent.width
                            text: page.city.name
                            font.pixelSize: 16
                            font.weight: Font.Medium
                            color: page.textColor
                            elide: Text.ElideRight
                        }
                    }
                    SymbolIcon {
                        kind: "chevron"
                        width: 24
                        height: 24
                        rotation: 90
                        color: page.textSecondaryColor
                        x: parent.width - 12 - width
                        y: (parent.height - height) / 2
                    }
                }
            }

            TextField {
                id: searchField
                visible: !page.needsSetup
                Layout.fillWidth: true
                Layout.topMargin: 12
                implicitHeight: 56
                leftPadding: 48
                rightPadding: 48
                topPadding: 0
                bottomPadding: 0
                font.pixelSize: 16
                color: page.textColor
                // Drawn below: the style would float its own hint over the border.
                verticalAlignment: TextInput.AlignVCenter
                inputMethodHints: Qt.ImhNoPredictiveText
                Accessible.name: page.city.searchHint
                EnterKey.type: Qt.EnterKeySearch
                onTextChanged: debounce.restart()
                onAccepted: {
                    debounce.stop()
                    page.search()
                    page.keyboard.hide()
                }
                background: Rectangle {
                    radius: 12
                    color: page.surfaceColor
                    border.width: searchField.activeFocus ? 2 : 1
                    border.color: searchField.activeFocus ? page.t.primary : page.t.outline
                    Behavior on border.color { ColorAnimation { duration: 100 } }
                }
                Label {
                    visible: searchField.text.length === 0
                    x: searchField.leftPadding
                    width: parent.width - searchField.leftPadding - searchField.rightPadding
                    y: (parent.height - height) / 2
                    text: page.city.searchHint
                    font.pixelSize: 16
                    color: page.textSecondaryColor
                    elide: Text.ElideRight
                }
                SymbolIcon {
                    kind: "search"
                    width: 20
                    height: 20
                    x: 16
                    y: (parent.height - height) / 2
                    color: searchField.activeFocus ? page.t.primary : page.textSecondaryColor
                }
                IconButton {
                    visible: searchField.text.length > 0
                    kind: "close"
                    iconSize: 20
                    iconColor: page.textSecondaryColor
                    x: parent.width - width
                    y: (parent.height - height) / 2
                    Accessible.name: qsTr("Clear")
                    onClicked: {
                        searchField.clear()
                        debounce.stop()
                        page.search()
                        searchField.forceActiveFocus()
                    }
                }
            }

            Rectangle {
                visible: page.needsSetup
                Layout.fillWidth: true
                Layout.topMargin: 12
                implicitHeight: setupColumn.implicitHeight + 32
                radius: 12
                color: page.t.primaryContainer
                ColumnLayout {
                    id: setupColumn
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 16
                    }
                    spacing: 12
                    RowLayout {
                        spacing: 12
                        SymbolIcon {
                            kind: "info"
                            color: page.t.contentOnPrimaryContainer
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24
                        }
                        Label {
                            text: qsTr("Needs an account")
                            font.pixelSize: 16
                            font.weight: Font.Medium
                            color: page.t.contentOnPrimaryContainer
                            Layout.fillWidth: true
                        }
                    }
                    Label {
                        text: qsTr("%1 asks for a free account before it shares departures. It takes a few minutes and is stored encrypted on this device.").arg(page.city.name)
                        font.pixelSize: 14
                        lineHeight: 1.4
                        color: page.t.contentOnPrimaryContainer
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }
                    AppButton {
                        kind: "primary"
                        text: qsTr("Set up %1").arg(page.city.name)
                        onClicked: page.StackView.view.push(Qt.resolvedUrl("CitySettingsPage.qml"), { providerId: page.city.id })
                    }
                }
            }

            Item {
                id: area
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.topMargin: 8

                AddStopEmpty {
                    visible: !page.needsSetup && !request.busy && page.results.length === 0
                             && page.message === ""
                    x: 16
                    y: area.height * 0.2
                    width: area.width - 32
                    title: qsTr("Search for a stop")
                    body: qsTr("Type at least two letters of the stop's name.")
                }
                AddStopEmpty {
                    visible: !page.needsSetup && !request.busy && !page.failed && page.message !== ""
                    x: 16
                    y: area.height * 0.2
                    width: area.width - 32
                    title: page.message
                    body: qsTr("Check the spelling or try a shorter name.")
                }
                BusyIndicator {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 32
                    width: 32
                    height: 32
                    Material.accent: page.t.primary
                    running: request.busy
                    opacity: running ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }
                Rectangle {
                    visible: page.failed && page.message !== "" && !request.busy
                    width: parent.width
                    height: errorRow.implicitHeight + 24
                    radius: 12
                    color: page.t.errorContainer
                    RowLayout {
                        id: errorRow
                        anchors {
                            left: parent.left
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                            margins: 12
                        }
                        spacing: 12
                        SymbolIcon {
                            kind: "warning"
                            color: page.t.contentOnErrorContainer
                            Layout.preferredWidth: 20
                            Layout.preferredHeight: 20
                            Layout.alignment: Qt.AlignTop
                        }
                        Label {
                            text: page.message
                            font.pixelSize: 14
                            color: page.t.contentOnErrorContainer
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }
                    }
                }
                Rectangle {
                    visible: page.results.length > 0
                    width: area.width
                    height: Math.min(resultList.contentHeight + 2, area.height)
                    radius: 12
                    color: page.surfaceColor
                    border.width: page.t.dark ? 0 : 1
                    border.color: page.dividerColor
                    ListView {
                        id: resultList
                        anchors.fill: parent
                        anchors.margins: 1
                        clip: true
                        model: page.results
                        footer: Item { width: 1; height: 8 }
                        onDragStarted: page.keyboard.hide()
                        delegate: ItemDelegate {
                            id: row
                            required property var modelData
                            required property int index
                            readonly property var parts: page.detailParts(modelData.detail)
                            readonly property bool last: index === ListView.view.count - 1
                            width: ListView.view.width
                            leftPadding: 16
                            rightPadding: 16
                            topPadding: 12
                            bottomPadding: 12
                            implicitHeight: Math.max(64, contentItem.implicitHeight + 24)
                            Accessible.name: modelData.name + (modelData.detail ? ", " + modelData.detail : "")
                            onClicked: page.add(modelData)
                            background: Rectangle {
                                color: row.down ? Qt.tint(page.surfaceColor, page.t.pressed) : "transparent"
                                topLeftRadius: row.index === 0 ? 11 : 0
                                topRightRadius: row.index === 0 ? 11 : 0
                                bottomLeftRadius: row.last ? 11 : 0
                                bottomRightRadius: row.last ? 11 : 0
                                Behavior on color { ColorAnimation { duration: 100 } }
                                Rectangle {
                                    visible: !row.last
                                    x: 16
                                    width: parent.width - 32
                                    height: 1
                                    anchors.bottom: parent.bottom
                                    color: page.dividerColor
                                }
                            }
                            contentItem: RowLayout {
                                spacing: 12
                                ColumnLayout {
                                    spacing: 2
                                    Layout.fillWidth: true
                                    Label {
                                        text: row.modelData.name
                                        font.pixelSize: 16
                                        font.weight: Font.Medium
                                        color: page.textColor
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Label {
                                        visible: row.parts.area !== ""
                                        text: row.parts.area + (row.parts.modes.length ? " · " : "")
                                        font.pixelSize: 14
                                        color: page.textSecondaryColor
                                        wrapMode: Text.Wrap
                                        Layout.fillWidth: true
                                        Accessible.ignored: true
                                    }
                                    ModeTags {
                                        visible: row.parts.modes.length > 0
                                        modes: row.parts.modes
                                        ringColor: page.t.dark ? Qt.rgba(1, 1, 1, 0.18) : "transparent"
                                        labelColor: page.textSecondaryColor
                                        unknownColor: page.textTertiaryColor
                                        Layout.fillWidth: true
                                    }
                                }
                                SymbolIcon {
                                    kind: "chevron"
                                    color: page.textTertiaryColor
                                    Layout.preferredWidth: 20
                                    Layout.preferredHeight: 20
                                }
                            }
                        }
                    }
                }
            }

            AttributionLabel {
                visible: !page.keyboard.visible
                providerId: page.city.id
                Layout.fillWidth: true
            }
        },
        Popup {
            id: citySheet
            parent: Overlay.overlay
            modal: true
            padding: 0
            x: 0
            width: parent.width
            height: Math.min(parent.height * 0.75, 72 + cityList.contentHeight + page.clearBottom)
            y: parent.height - height
            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
            Material.elevation: 6
            Overlay.modal: Rectangle { color: page.t.scrim }
            enter: Transition {
                NumberAnimation { property: "y"; from: citySheet.parent.height
                                  to: citySheet.parent.height - citySheet.height
                                  duration: 220; easing.type: Easing.OutCubic }
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 120 }
            }
            exit: Transition {
                NumberAnimation { property: "y"; to: citySheet.parent.height
                                  duration: 160; easing.type: Easing.InCubic }
            }
            onOpened: cityList.positionViewAtIndex(page.cityIndex, ListView.Center)
            background: Rectangle {
                color: page.surfaceColor
                topLeftRadius: 28
                topRightRadius: 28
            }
            contentItem: Item {
                Rectangle {
                    width: 32
                    height: 4
                    radius: 2
                    y: 12
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: page.t.outline
                }
                Label {
                    x: 24
                    y: 28
                    height: 32
                    verticalAlignment: Text.AlignVCenter
                    text: qsTr("City")
                    font.pixelSize: 20
                    font.weight: Font.Medium
                    color: page.textColor
                }
                Rectangle {
                    y: 71
                    width: parent.width
                    height: 1
                    color: page.dividerColor
                }
                ListView {
                    id: cityList
                    y: 72
                    width: parent.width
                    height: parent.height - 72
                    clip: true
                    bottomMargin: page.clearBottom
                    boundsBehavior: Flickable.StopAtBounds
                    model: page.cities
                    delegate: ItemDelegate {
                        id: cityRow
                        required property var modelData
                        required property int index
                        readonly property bool current: index === page.cityIndex
                        width: ListView.view.width
                        implicitHeight: 56
                        leftPadding: 24
                        rightPadding: 24
                        topPadding: 0
                        bottomPadding: 0
                        Accessible.name: modelData.name
                        onClicked: {
                            citySheet.close()
                            page.pickCity(index)
                        }
                        background: Rectangle {
                            color: cityRow.down ? Qt.tint(page.surfaceColor, page.t.pressed)
                                 : cityRow.current ? page.t.selected : page.surfaceColor
                        }
                        contentItem: RowLayout {
                            spacing: 12
                            Label {
                                text: cityRow.modelData.name
                                font.pixelSize: 16
                                font.weight: cityRow.current ? Font.Medium : Font.Normal
                                color: page.textColor
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                                Layout.fillWidth: true
                            }
                            SymbolIcon {
                                visible: cityRow.current
                                kind: "check"
                                color: page.t.primary
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                            }
                        }
                    }
                }
            }
        }
    ]
}
