import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"

Page {
    id: page

    property var stop
    readonly property var board: app.board
    readonly property bool inFront: status === PageStatus.Active && Qt.application.active

    // Stands in for a row that is about to be removed.
    readonly property var blank: ({ line: "", direction: "", mode: "bus", time: 0, plannedTime: 0,
                                    realtime: true, delayMinutes: 0, platform: "", cancelled: false })

    // Handing the array itself to the view would rebuild it, and lose the
    // scroll position, on every refresh. Only the number of rows changes.
    function syncRows() {
        var wanted = board.visibleDepartures.length
        while (rows.count > wanted)
            rows.remove(rows.count - 1)
        while (rows.count < wanted)
            rows.append({})
    }

    function details(departure) {
        var parts = [Qt.formatTime(new Date(departure.plannedTime), "HH:mm")]
        if (departure.cancelled)
            parts.push(qsTr("cancelled"))
        else if (departure.delayMinutes !== 0)
            parts.push((departure.delayMinutes > 0 ? "+" : "") + qsTr("%1 min").arg(departure.delayMinutes))
        if (!departure.realtime)
            parts.push(qsTr("scheduled"))
        if (departure.platform)
            parts.push(qsTr("platform %1").arg(departure.platform))
        return parts.join(" · ")
    }

    onStatusChanged: if (status === PageStatus.Activating) board.show(stop)
    Component.onCompleted: syncRows()
    onInFrontChanged: if (inFront) board.refreshIfStale()

    Timer { interval: page.board.freshFor; repeat: true; running: page.inFront; onTriggered: page.board.refresh() }
    Timer { interval: 5000; repeat: true; running: page.inFront; onTriggered: page.board.now = Date.now() }

    ListModel { id: rows }
    Connections {
        target: page.board
        onVisibleDeparturesChanged: page.syncRows()
        // The cover can move to another stop: the page on screen follows.
        onStopChanged: {
            if (page.status !== PageStatus.Active || !page.board.stop)
                return
            if (page.board.stop.id !== page.stop.id || page.board.stop.provider !== page.stop.provider) {
                page.stop = page.board.stop
                list.scrolled = false
            }
        }
    }

    SilicaListView {
        id: list
        // The header grows when the line buttons arrive; stay at the top then,
        // unless the user has scrolled.
        property bool scrolled: false

        anchors.fill: parent
        model: rows
        onMovementStarted: scrolled = true

        PullDownMenu {
            busy: page.board.busy
            MenuItem {
                visible: page.board.selected.length > 0
                text: qsTr("Show all lines")
                onClicked: page.board.select([])
            }
            MenuItem {
                text: qsTr("Refresh")
                onClicked: page.board.refresh()
            }
        }

        header: Column {
            width: parent.width
            onHeightChanged: if (!list.scrolled) list.positionViewAtBeginning()

            PageHeader { title: page.stop.name }

            // The line filter.
            Flow {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                spacing: Theme.paddingSmall
                visible: page.board.lines.length > 1 || page.board.selected.length > 0

                Repeater {
                    model: page.board.lines
                    BackgroundItem {
                        id: chip
                        readonly property bool chosen: page.board.selected.indexOf(modelData) !== -1
                        width: Math.max(Theme.itemSizeSmall, chipLabel.implicitWidth + 2 * Theme.paddingMedium)
                        height: Theme.itemSizeExtraSmall
                        onClicked: page.board.toggle(modelData)

                        Rectangle {
                            anchors.fill: parent
                            radius: Theme.paddingSmall
                            color: chip.chosen ? Theme.rgba(Theme.highlightBackgroundColor, 0.6)
                                               : Theme.rgba(Theme.primaryColor, 0.1)
                        }
                        Label {
                            id: chipLabel
                            anchors.centerIn: parent
                            font.pixelSize: Theme.fontSizeSmall
                            color: chip.chosen || chip.highlighted ? Theme.highlightColor : Theme.primaryColor
                            text: modelData
                        }
                    }
                }
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                visible: text !== ""
                wrapMode: Text.Wrap
                color: Theme.errorColor
                text: page.board.message
            }

            Item { width: 1; height: Theme.paddingMedium }
        }

        delegate: ListItem {
            id: item
            contentHeight: Theme.itemSizeMedium
            readonly property var departure: page.board.visibleDepartures[index] || page.blank

            LineBadge {
                id: badge
                anchors.verticalCenter: parent.verticalCenter
                x: Theme.horizontalPageMargin
                line: item.departure.line
                mode: item.departure.mode
            }
            Column {
                anchors {
                    verticalCenter: parent.verticalCenter
                    left: badge.right
                    right: countdown.left
                    leftMargin: Theme.paddingMedium
                    rightMargin: Theme.paddingMedium
                }
                Label {
                    width: parent.width
                    truncationMode: TruncationMode.Fade
                    font.pixelSize: Theme.fontSizeSmall
                    font.strikeout: item.departure.cancelled
                    text: item.departure.direction
                }
                Label {
                    width: parent.width
                    truncationMode: TruncationMode.Fade
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: item.departure.cancelled || item.departure.delayMinutes > 2 ? Theme.errorColor
                                                                             : Theme.secondaryColor
                    text: page.details(item.departure)
                }
            }
            Label {
                id: countdown
                anchors {
                    verticalCenter: parent.verticalCenter
                    right: parent.right
                    rightMargin: Theme.horizontalPageMargin
                }
                color: Theme.highlightColor
                text: page.board.countdown(item.departure)
            }
        }

        footer: Attribution {
            width: parent.width
            providerId: page.stop ? page.stop.provider : ""
            suffix: page.board.updated
                    ? " \u00b7 " + qsTr("updated %1").arg(Qt.formatTime(new Date(page.board.updated), "HH:mm:ss"))
                    : ""
        }

        ViewPlaceholder {
            enabled: list.count === 0 && (page.board.filteredOut
                                          || (!page.board.busy && page.board.message === ""))
            text: page.board.filteredOut
                  ? qsTr("No upcoming departures for the selected lines: %1").arg(page.board.selected.join(", "))
                  : qsTr("No upcoming departures")
            hintText: page.board.filteredOut ? qsTr("Pull down to show all lines") : ""
        }

        VerticalScrollDecorator { }
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: page.board.busy && list.count === 0
    }
}
