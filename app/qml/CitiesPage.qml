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
    largeTitle: glassy
    scroller: list

    property var cities: []
    property var favorites: []
    // Counts the visits, so that the account state is read again.
    property int visit: 0
    // Entries at the top of `cities` that were favorites when the page was opened.
    property int favoriteCount: 0

    // The order only changes between visits, so that a tapped city stays put.
    function reload() {
        const y = list ? list.contentY - list.originY : 0
        cities = Store.favoritesFirst(Registry.all())
        favorites = Store.favorites()
        favoriteCount = cities.filter(c => favorites.indexOf(c.id) !== -1).length
        visit++
        // A new model scrolls to the top; stay where the user was.
        restore = y
        if (list)
            settle.restart()
    }

    property real restore: 0
    // The list is laid out after the model changes; only then is its top known.
    Timer {
        id: settle
        interval: 30
        onTriggered: {
            if (page.restore > 1)
                list.contentY = list.originY + page.restore
            else
                list.contentY = list.originY - list.topMargin
        }
    }

    function setUp(id) {
        page.StackView.view.push(Qt.resolvedUrl("CitySettingsPage.qml"), { providerId: id })
    }

    StackView.onActivating: reload()
    Component.onCompleted: reload()

    readonly property string infoText: qsTr("Tap your favorite cities. Only they are listed when you add a stop; with none chosen, all are.")

    pageContent: ListView {
        id: list
        anchors.fill: parent
        clip: !page.glassy
        topMargin: page.glassy ? page.clearTop + page.largeTitleHeight + 8 : page.clearTop
        bottomMargin: page.glassy ? page.clearBottom + 24 : 0
        model: page.cities
        header: page.glassy ? iosHeader : infoHeader
        footer: page.glassy ? null : listFooter
        delegate: page.glassy ? iosDelegate : cityDelegate
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
    }

    Component {
        id: iosHeader
        // The words under the large title, in the way of a footer of iOS.
        Label {
            width: ListView.view.width
            leftPadding: page.ios.groupInset * 2
            rightPadding: page.ios.groupInset * 2
            bottomPadding: 12
            wrapMode: Text.Wrap
            font.pixelSize: page.ios.footnote
            lineHeight: 1.2
            color: page.ios.labelSecondary
            text: page.infoText
        }
    }

    Component {
        id: infoHeader
        Item {
            width: ListView.view.width
            implicitHeight: infoCard.implicitHeight + 12
            height: implicitHeight
            Rectangle {
                id: infoCard
                x: 12
                y: 8
                width: parent.width - 24
                implicitHeight: infoRow.implicitHeight + 24
                height: implicitHeight
                radius: 12
                color: page.surfaceVariantColor
                RowLayout {
                    id: infoRow
                    x: 16
                    y: 12
                    width: parent.width - 32
                    spacing: 12
                    SymbolIcon {
                        kind: "info"
                        color: page.textSecondaryColor
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20
                        Layout.alignment: Qt.AlignTop
                        Layout.topMargin: 2
                    }
                    Label {
                        Layout.fillWidth: true
                        text: page.infoText
                        wrapMode: Text.Wrap
                        font.pixelSize: 14
                        lineHeight: 1.35
                        color: page.textSecondaryColor
                    }
                }
            }
        }
    }

    Component {
        id: listFooter
        Item {
            width: ListView.view.width
            height: 16 + page.clearBottom
        }
    }

    Component {
        id: cityDelegate
        Item {
            id: cell
            required property var modelData
            required property int index
            readonly property bool inFavorites: index < page.favoriteCount
            readonly property bool groupFirst: page.favoriteCount > 0
                ? (index === 0 || index === page.favoriteCount) : index === 0
            readonly property bool groupLast: index === page.cities.length - 1
                || (page.favoriteCount > 0 && index === page.favoriteCount - 1)
            readonly property bool showHeader: page.favoriteCount > 0
                && (index === 0 || index === page.favoriteCount)
            readonly property real headerHeight: showHeader ? 40 : 0

            width: ListView.view.width
            implicitHeight: headerHeight + row.implicitHeight
            height: implicitHeight

            Label {
                visible: cell.showHeader
                x: 28
                width: parent.width - 40
                height: cell.headerHeight
                topPadding: 16
                bottomPadding: 8
                verticalAlignment: Text.AlignBottom
                text: cell.inFavorites ? qsTr("Favorites") : qsTr("All cities")
                font.pixelSize: 12
                font.weight: Font.Medium
                font.letterSpacing: 0.5
                color: page.primaryColor
                elide: Text.ElideRight
            }

            ItemDelegate {
                id: row
                readonly property var modelData: cell.modelData
                readonly property bool favorite: page.favorites.indexOf(modelData.id) !== -1
                readonly property bool configurable: modelData.configFields.length > 0
                readonly property bool ready: page.visit > 0
                    && Transit.missingSettings(modelData.id, Store.settings(modelData.id)).length === 0
                x: 12
                y: cell.headerHeight
                width: parent.width - 24
                padding: 0
                leftPadding: 4
                rightPadding: 12
                implicitHeight: Math.max(configurable ? 64 : 56, content.implicitHeight + 16)
                Accessible.name: modelData.name
                Accessible.checkable: true
                Accessible.checked: favorite
                onClicked: {
                    const wanted = !favorite
                    Store.setFavorite(modelData.id, wanted)
                    page.favorites = Store.favorites()
                    if (wanted && !ready)
                        page.setUp(modelData.id)
                }
                background: Rectangle {
                    topLeftRadius: cell.groupFirst ? 12 : 0
                    topRightRadius: cell.groupFirst ? 12 : 0
                    bottomLeftRadius: cell.groupLast ? 12 : 0
                    bottomRightRadius: cell.groupLast ? 12 : 0
                    color: row.down || row.visualFocus ? Qt.tint(page.surfaceColor, page.t.pressed)
                                                       : page.surfaceColor
                    Behavior on color {
                        enabled: !row.down
                        ColorAnimation { duration: 100 }
                    }
                    Rectangle {
                        visible: !cell.groupLast
                        x: 60
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        height: 1
                        color: page.dividerColor
                    }
                }
                contentItem: RowLayout {
                    id: content
                    spacing: 8
                    Item {
                        Layout.preferredWidth: 48
                        Layout.preferredHeight: 48
                        SymbolIcon {
                            anchors.centerIn: parent
                            width: 24
                            height: 24
                            kind: "star"
                            filled: row.favorite
                            color: row.favorite ? page.primaryColor : page.textSecondaryColor
                            Behavior on color {
                                ColorAnimation { duration: 100 }
                            }
                        }
                    }
                    ColumnLayout {
                        id: names
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 4
                        Label {
                            text: row.modelData.name
                            font.pixelSize: 16
                            font.weight: Font.Medium
                            color: page.textColor
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Rectangle {
                            visible: row.configurable
                            implicitWidth: chipRow.implicitWidth + 16
                            implicitHeight: Math.max(24, chipRow.implicitHeight)
                            Layout.maximumWidth: names.width
                            radius: 8
                            color: row.ready ? page.t.primaryContainer : page.surfaceVariantColor
                            RowLayout {
                                id: chipRow
                                x: 8
                                width: parent.width - 16
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4
                                SymbolIcon {
                                    kind: row.ready ? "check" : "info"
                                    color: row.ready ? page.t.contentOnPrimaryContainer : page.textSecondaryColor
                                    Layout.preferredWidth: 12
                                    Layout.preferredHeight: 12
                                }
                                Label {
                                    Layout.fillWidth: true
                                    text: row.ready ? qsTr("Account saved") : qsTr("Needs an account")
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: row.ready ? page.t.contentOnPrimaryContainer : page.textSecondaryColor
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                    AppButton {
                        visible: row.configurable
                        kind: row.ready ? "text" : "tonal"
                        text: qsTr("Account")
                        Layout.alignment: Qt.AlignVCenter
                        onClicked: page.setUp(row.modelData.id)
                    }
                }
            }
        }
    }

    Component {
        id: iosDelegate
        Item {
            id: cell
            required property var modelData
            required property int index
            readonly property bool inFavorites: index < page.favoriteCount
            readonly property bool groupFirst: page.favoriteCount > 0
                ? (index === 0 || index === page.favoriteCount) : index === 0
            readonly property bool groupLast: index === page.cities.length - 1
                || (page.favoriteCount > 0 && index === page.favoriteCount - 1)
            readonly property bool showHeader: page.favoriteCount > 0
                && (index === 0 || index === page.favoriteCount)
            readonly property real headerHeight: showHeader ? 38 : 0

            width: ListView.view.width
            implicitHeight: headerHeight + row.implicitHeight
            height: implicitHeight

            Label {
                visible: cell.showHeader
                x: page.ios.groupInset * 2
                width: parent.width - 4 * page.ios.groupInset
                height: cell.headerHeight
                bottomPadding: 6
                verticalAlignment: Text.AlignBottom
                text: (cell.inFavorites ? qsTr("Favorites") : qsTr("All cities")).toUpperCase()
                font.pixelSize: page.ios.footnote
                color: page.ios.labelSecondary
                elide: Text.ElideRight
            }

            ItemDelegate {
                id: row
                readonly property var modelData: cell.modelData
                readonly property bool favorite: page.favorites.indexOf(modelData.id) !== -1
                readonly property bool configurable: modelData.configFields.length > 0
                readonly property bool ready: page.visit > 0
                    && Transit.missingSettings(modelData.id, Store.settings(modelData.id)).length === 0
                x: page.ios.groupInset
                y: cell.headerHeight
                width: parent.width - 2 * page.ios.groupInset
                padding: 0
                leftPadding: 0
                rightPadding: 16
                topPadding: 0
                bottomPadding: 0
                hoverEnabled: false
                implicitHeight: Math.max(configurable ? 56 : page.ios.rowMinHeight, content.implicitHeight + 8)
                Accessible.name: modelData.name
                Accessible.checkable: true
                Accessible.checked: favorite
                onFavoriteChanged: if (favorite) pop.restart()
                onClicked: {
                    const wanted = !favorite
                    Store.setFavorite(modelData.id, wanted)
                    page.favorites = Store.favorites()
                    if (wanted && !ready)
                        page.setUp(modelData.id)
                }
                background: Rectangle {
                    topLeftRadius: cell.groupFirst ? page.ios.groupRadius : 0
                    topRightRadius: cell.groupFirst ? page.ios.groupRadius : 0
                    bottomLeftRadius: cell.groupLast ? page.ios.groupRadius : 0
                    bottomRightRadius: cell.groupLast ? page.ios.groupRadius : 0
                    // At once on press, a short fade on release.
                    color: row.down ? page.ios.rowPressed : page.surfaceColor
                    Behavior on color { ColorAnimation { duration: row.down ? 0 : 120 } }
                    Rectangle {
                        visible: !cell.groupLast
                        x: 52
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        height: 0.5
                        color: page.dividerColor
                    }
                }
                contentItem: RowLayout {
                    id: content
                    spacing: 0
                    Item {
                        Layout.preferredWidth: 44
                        Layout.preferredHeight: 44
                        Layout.leftMargin: 8
                        SymbolIcon {
                            id: starIcon
                            anchors.centerIn: parent
                            width: 22
                            height: 22
                            kind: "star"
                            filled: row.favorite
                            color: row.favorite ? page.ios.star : page.ios.labelTertiary
                        }
                        SequentialAnimation {
                            id: pop
                            NumberAnimation { target: starIcon; property: "scale"; to: 1.15; duration: 90 }
                            NumberAnimation { target: starIcon; property: "scale"; to: 1; duration: 90 }
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 1
                        Label {
                            text: row.modelData.name
                            font.pixelSize: page.ios.body
                            color: page.textColor
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            Accessible.ignored: true
                        }
                        Label {
                            visible: row.configurable
                            text: row.ready ? qsTr("Account saved") : qsTr("Needs an account")
                            font.pixelSize: page.ios.footnote
                            color: row.ready ? page.ios.green : page.ios.labelSecondary
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            Accessible.ignored: true
                        }
                    }
                    AbstractButton {
                        id: accountButton
                        visible: row.configurable
                        text: qsTr("Account")
                        implicitWidth: accountLabel.implicitWidth + 16
                        implicitHeight: 44
                        Layout.alignment: Qt.AlignVCenter
                        contentItem: Label {
                            id: accountLabel
                            text: accountButton.text
                            font.pixelSize: page.ios.body
                            color: page.ios.tint
                            opacity: accountButton.down ? 0.4 : 1
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: page.setUp(row.modelData.id)
                    }
                }
            }
        }
    }
}
