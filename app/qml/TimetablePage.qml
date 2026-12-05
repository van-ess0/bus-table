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
    property var stop
    // The saved stop changed: its line filter.
    signal changed
    title: stop.name

    property var departures: []
    property var selected: stop.lines.slice()
    readonly property var visibleDepartures: Transit.filterByLines(departures, selected)
    // The filter as it was on opening. Not updated on taps: buttons must not jump.
    property var pinned: []
    readonly property var lines: Transit.filterChoices(departures, selected, pinned)
    // True when there are departures, but the filter hides all of them.
    readonly property bool filteredOut: departures.length > 0 && visibleDepartures.length === 0
    Component.onCompleted: pinned = stop.lines.slice()
    property string message: ""
    property double now: Date.now()
    property double updated: 0
    readonly property bool inFront: StackView.status === StackView.Active && Application.state === Qt.ApplicationActive

    function refresh() {
        var target = stop
        request.start(function (done) {
            return Transit.departures(target.provider, target.id, Store.settings(target.provider), done)
        }, function (error, list) {
            page.now = Date.now()
            if (error) {
                // Old departures stay on screen, below the error.
                page.message = error.message
                page.departures = Transit.sortUpcoming(page.departures, page.now)
            } else {
                page.message = ""
                page.departures = list
                page.updated = page.now
            }
        })
    }

    function toggle(line) {
        var next = selected.slice()
        var i = next.indexOf(line)
        if (i === -1)
            next.push(line)
        else
            next.splice(i, 1)
        select(next)
    }

    function select(chosen) {
        selected = chosen
        stop = { provider: stop.provider, id: stop.id, name: stop.name, lines: chosen }
        Store.saveStop(stop)
        changed()
    }

    // Set when the window shows Refresh itself, outside the bar.
    property bool refreshInStrip: false

    onInFrontChanged: if (inFront) refresh()

    ToolButton {
        visible: !page.refreshInStrip
        contentItem: Item {
            implicitWidth: 44
            implicitHeight: 44
            SymbolIcon {
                anchors.centerIn: parent
                kind: "refresh"
                width: 24
                height: width
            }
        }
        Accessible.name: qsTr("Refresh")
        onClicked: page.refresh()
    }

    pageContent: [
        TransitRequest { id: request },
        Timer { interval: 30000; repeat: true; running: page.inFront; onTriggered: page.refresh() },
        Timer { interval: 5000; repeat: true; running: page.inFront; onTriggered: page.now = Date.now() },
        ColumnLayout {
            anchors.fill: parent
            anchors.topMargin: page.clearTop
            anchors.bottomMargin: page.clearBottom
            spacing: 0
            ProgressBar {
                indeterminate: true
                opacity: request.busy ? 1 : 0
                Layout.fillWidth: true
            }
            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: chips.height
                Layout.leftMargin: 12
                Layout.rightMargin: 12
                contentWidth: chips.width
                clip: true
                visible: page.lines.length > 1 || page.selected.length > 0
                Row {
                    id: chips
                    spacing: 6
                    Repeater {
                        model: page.lines
                        Button {
                            required property string modelData
                            text: modelData
                            highlighted: page.selected.indexOf(modelData) !== -1
                            onClicked: page.toggle(modelData)
                        }
                    }
                }
            }
            Label {
                text: page.message
                visible: text !== ""
                color: page.errorColor
                wrapMode: Text.Wrap
                padding: 16
                Layout.fillWidth: true
            }
            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: page.visibleDepartures
                // Pulling the list down past its top and letting go refreshes,
                // with departures in it or not.
                readonly property real pull: Math.max(0, originY - contentY)
                readonly property real pullEnough: 64
                flickableDirection: Flickable.VerticalFlick
                boundsBehavior: Flickable.DragOverBounds
                onDragEnded: if (pull >= pullEnough) page.refresh()
                Label {
                    // Just above the first row, so that pulling brings it into view.
                    y: list.pull - height - 16
                    width: list.width
                    visible: list.dragging && list.pull > 0
                    horizontalAlignment: Text.AlignHCenter
                    opacity: 0.7
                    text: list.pull >= list.pullEnough ? qsTr("Release to refresh") : qsTr("Pull to refresh")
                }
                delegate: ItemDelegate {
                    id: row
                    required property var modelData
                    readonly property int minutes: Transit.minutesUntil(modelData.time, page.now)
                    width: ListView.view.width
                    contentItem: RowLayout {
                        spacing: 12
                        Rectangle {
                            Layout.preferredWidth: 56
                            Layout.preferredHeight: 28
                            radius: 4
                            color: Transit.modeColor(row.modelData.mode)
                            Label {
                                anchors.fill: parent
                                anchors.margins: 3
                                text: row.modelData.line
                                color: "white"
                                font.bold: true
                                fontSizeMode: Text.HorizontalFit
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Label {
                                text: row.modelData.direction
                                font.strikeout: row.modelData.cancelled
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Label {
                                readonly property var d: row.modelData
                                text: {
                                    var parts = [Qt.formatTime(new Date(d.plannedTime), "HH:mm")]
                                    if (d.cancelled)
                                        parts.push(qsTr("cancelled"))
                                    else if (d.delayMinutes !== 0)
                                        parts.push((d.delayMinutes > 0 ? "+" : "") + d.delayMinutes + " min")
                                    if (!d.realtime)
                                        parts.push(qsTr("scheduled"))
                                    if (d.platform)
                                        parts.push(qsTr("platform %1").arg(d.platform))
                                    return parts.join(" · ")
                                }
                                color: d.cancelled || d.delayMinutes > 2 ? page.errorColor : page.palette.text
                                opacity: 0.7
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                        Label {
                            text: row.modelData.cancelled ? "–"
                                : row.minutes === 0 ? qsTr("now") : row.minutes + " min"
                            font.pixelSize: 18
                            font.bold: true
                        }
                    }
                }
                Column {
                    anchors.centerIn: parent
                    width: parent.width - 48
                    spacing: 12
                    visible: list.count === 0 && (page.filteredOut || (!request.busy && page.message === ""))
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        text: page.filteredOut
                              ? qsTr("No upcoming departures for the selected lines: %1").arg(page.selected.join(", "))
                              : qsTr("No upcoming departures")
                    }
                    Button {
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: page.filteredOut
                        text: qsTr("Show all lines")
                        onClicked: page.select([])
                    }
                }
            }
            AttributionLabel {
                providerId: page.stop.provider
                suffix: page.updated ? " · " + qsTr("updated %1").arg(Qt.formatTime(new Date(page.updated), "HH:mm:ss")) : ""
                Layout.fillWidth: true
            }
        }
    ]
}
