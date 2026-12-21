pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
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
    // The first departure that is not cancelled, in the filtered list; -1 if none.
    readonly property int nextIndex: {
        for (let i = 0; i < visibleDepartures.length; i++) {
            if (!visibleDepartures[i].cancelled)
                return i
        }
        return -1
    }
    // Colors only this page uses.
    readonly property bool dark: t.dark
    readonly property color nextFill: dark ? "#1B2D2B" : "#E4F2EF"
    readonly property color chipFill: dark ? "#243030" : "#E6EFED"
    readonly property color chipFillNext: dark ? "#26403C" : "#FFFFFF"
    readonly property color skeletonFill: dark ? "#243030" : "#E6EFED"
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

    IconButton {
        id: refreshButton
        visible: !page.glassy && !page.refreshInStrip
        kind: "refresh"
        iconColor: page.textColor
        Accessible.name: qsTr("Refresh")
        onClicked: page.refresh()
        RotationAnimator {
            target: refreshButton
            from: 0
            to: -360 // the arrow of the icon runs counter-clockwise
            duration: 900
            easing.type: Easing.Linear
            loops: Animation.Infinite
            running: request.busy && refreshButton.visible
            onRunningChanged: if (!running) refreshButton.rotation = 0
        }
    }
    ToolButton {
        visible: page.glassy && !page.refreshInStrip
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
        // Over the bar's divider, so that it takes no room.
        ProgressBar {
            z: 3
            visible: !page.glassy
            opacity: request.busy ? 1 : 0
            indeterminate: true
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: 3
            Material.accent: page.primaryColor
            background: Item { }
            Behavior on opacity { NumberAnimation { duration: 150 } }
        },
        ColumnLayout {
            anchors.fill: parent
            anchors.topMargin: page.clearTop
            anchors.bottomMargin: page.clearBottom
            spacing: 0
            ProgressBar {
                visible: page.glassy
                indeterminate: true
                opacity: request.busy ? 1 : 0
                Layout.fillWidth: true
            }
            Item {
                id: chipRow
                visible: !page.glassy && (page.lines.length > 1 || page.selected.length > 0)
                Layout.fillWidth: true
                Layout.preferredHeight: 49
                Flickable {
                    id: chipFlick
                    anchors.fill: parent
                    anchors.bottomMargin: 1
                    leftMargin: 16
                    rightMargin: 16
                    contentWidth: chipsRow.width
                    contentHeight: height
                    clip: true
                    flickableDirection: Flickable.HorizontalFlick
                    boundsBehavior: Flickable.StopAtBounds
                    Row {
                        id: chipsRow
                        spacing: 8
                        Repeater {
                            model: page.lines
                            Chip {
                                required property string modelData
                                text: modelData
                                selected: page.selected.indexOf(modelData) !== -1
                                onClicked: page.toggle(modelData)
                            }
                        }
                    }
                }
                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 1
                    width: 24
                    enabled: false
                    visible: chipFlick.contentX + chipFlick.width < chipFlick.contentWidth + chipFlick.rightMargin - 1
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Qt.rgba(page.bgColor.r, page.bgColor.g, page.bgColor.b, 0) }
                        GradientStop { position: 1; color: page.bgColor }
                    }
                }
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: page.dividerColor
                }
            }
            Flickable {
                visible: page.glassy && (page.lines.length > 1 || page.selected.length > 0)
                Layout.fillWidth: true
                Layout.preferredHeight: chips.height
                Layout.leftMargin: 12
                Layout.rightMargin: 12
                contentWidth: chips.width
                clip: true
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
            ErrorBanner {
                visible: !page.glassy && text !== ""
                text: page.message
            }
            Label {
                text: page.message
                visible: page.glassy && text !== ""
                color: page.errorColor
                wrapMode: Text.Wrap
                padding: 16
                Layout.fillWidth: true
            }
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                ListView {
                    id: list
                    anchors.fill: parent
                    clip: true
                    model: page.visibleDepartures
                    // Pulling the list down past its top and letting go refreshes,
                    // with departures in it or not.
                    readonly property real pull: Math.max(0, originY - contentY)
                    readonly property real pullEnough: 64
                    flickableDirection: Flickable.VerticalFlick
                    boundsBehavior: Flickable.DragOverBounds
                    onDragEnded: if (pull >= pullEnough) page.refresh()
                    delegate: page.glassy ? legacyRow : androidRow
                    Label {
                        // Just above the first row, so that pulling brings it into view.
                        y: list.pull - height - 16
                        width: list.width
                        visible: page.glassy && list.dragging && list.pull > 0
                        horizontalAlignment: Text.AlignHCenter
                        opacity: 0.7
                        text: list.pull >= list.pullEnough ? qsTr("Release to refresh") : qsTr("Pull to refresh")
                    }
                    Row {
                        // The same, in the Android design.
                        readonly property real progress: Math.min(1, list.pull / list.pullEnough)
                        readonly property color tint: list.pull >= list.pullEnough ? page.primaryColor : page.textTertiaryColor
                        y: list.pull - height - 16
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 8
                        visible: !page.glassy && list.dragging && list.pull > 0
                        SymbolIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            kind: "refresh"
                            width: 20
                            height: 20
                            color: parent.tint
                            rotation: -parent.progress * 180
                            opacity: parent.progress
                        }
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: parent.tint
                            text: list.pull >= list.pullEnough ? qsTr("Release to refresh") : qsTr("Pull to refresh")
                        }
                    }
                    Column {
                        anchors.centerIn: parent
                        width: parent.width - 48
                        spacing: 12
                        visible: page.glassy && list.count === 0 && (page.filteredOut || (!request.busy && page.message === ""))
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
                // First load: gray rows where the departures will be.
                Column {
                    id: skeleton
                    width: parent.width
                    visible: !page.glassy && page.departures.length === 0 && request.busy
                             && page.message === "" && !page.filteredOut
                    SequentialAnimation on opacity {
                        running: skeleton.visible
                        loops: Animation.Infinite
                        NumberAnimation { from: 1; to: 0.5; duration: 800; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 0.5; to: 1; duration: 800; easing.type: Easing.InOutSine }
                    }
                    Repeater {
                        model: 7
                        Item {
                            width: skeleton.width
                            height: 64
                            Rectangle {
                                x: 16
                                y: 18
                                width: 56
                                height: 28
                                radius: 6
                                color: page.skeletonFill
                            }
                            Rectangle {
                                x: 84
                                y: 14
                                width: 168
                                height: 14
                                radius: 4
                                color: page.skeletonFill
                            }
                            Rectangle {
                                x: 84
                                y: 34
                                width: 96
                                height: 12
                                radius: 4
                                color: page.skeletonFill
                            }
                            Rectangle {
                                x: parent.width - 16 - width
                                y: 14
                                width: 48
                                height: 20
                                radius: 4
                                color: page.skeletonFill
                            }
                            Rectangle {
                                x: 16
                                y: 63
                                width: parent.width - 16
                                height: 1
                                color: page.dividerColor
                            }
                        }
                    }
                }
                EmptyState {
                    visible: !page.glassy && list.count === 0
                             && (page.filteredOut || (!request.busy && page.message === ""))
                    title: page.filteredOut
                           ? qsTr("No upcoming departures for the selected lines: %1").arg(page.selected.join(", "))
                           : qsTr("No upcoming departures")
                    AppButton {
                        visible: page.filteredOut
                        kind: "tonal"
                        text: qsTr("Show all lines")
                        onClicked: page.select([])
                    }
                }
            }
            Item {
                Layout.fillWidth: true
                implicitHeight: (page.glassy ? 0 : 1) + attribution.implicitHeight
                Rectangle {
                    visible: !page.glassy
                    width: parent.width
                    height: 1
                    color: page.dividerColor
                }
                AttributionLabel {
                    id: attribution
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    providerId: page.stop.provider
                    suffix: page.updated ? " · " + qsTr("updated %1").arg(Qt.formatTime(new Date(page.updated), "HH:mm:ss")) : ""
                    font.pixelSize: page.glassy ? 11 : 12
                    opacity: page.glassy ? (link ? 0.7 : 0.5) : 1
                    color: page.glassy ? palette.windowText : page.textTertiaryColor
                    padding: page.glassy ? 8 : 12
                }
            }
        },
        Component {
            id: legacyRow
    ItemDelegate {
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
        },
        Component {
            id: androidRow
            ItemDelegate {
                id: row
                required property var modelData
                required property int index
                readonly property var d: modelData
                readonly property int minutes: Transit.minutesUntil(d.time, page.now)
                readonly property bool isNext: index === page.nextIndex
                readonly property bool late: !d.cancelled && d.delayMinutes > 2
                readonly property string countdown: d.cancelled ? "–"
                    : minutes === 0 ? qsTr("now") : minutes + " min"
                readonly property var statuses: {
                    var list = []
                    if (d.cancelled)
                        list.push({ text: qsTr("cancelled"), alert: true })
                    else if (d.delayMinutes > 2)
                        list.push({ text: "+" + d.delayMinutes + " min", alert: true })
                    else if (d.delayMinutes !== 0)
                        list.push({ text: (d.delayMinutes > 0 ? "+" : "") + d.delayMinutes + " min", alert: false })
                    if (!d.realtime)
                        list.push({ text: qsTr("scheduled"), alert: false })
                    return list
                }
                width: ListView.view.width
                implicitHeight: Math.max(64, implicitContentHeight + 20)
                topPadding: 10
                bottomPadding: 10
                leftPadding: 16
                rightPadding: 16
                hoverEnabled: false
                Accessible.name: d.line + " " + d.direction + ", " + countdown
                                 + (d.cancelled ? ", " + qsTr("cancelled") : "")
                background: Rectangle {
                    color: row.isNext ? page.nextFill : "transparent"
                    Rectangle {
                        visible: row.isNext
                        width: 3
                        height: parent.height
                        color: page.primaryColor
                    }
                    Rectangle {
                        visible: row.index !== ListView.view.count - 1
                        x: 16
                        y: parent.height - 1
                        width: parent.width - 16
                        height: 1
                        color: page.dividerColor
                    }
                }
                contentItem: RowLayout {
                    spacing: 12
                    LineBadge {
                        text: row.d.line
                        fill: Transit.modeColor(row.d.mode)
                        dimmed: row.d.cancelled
                        Layout.alignment: Qt.AlignTop
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignTop
                        spacing: 4
                        Label {
                            text: row.d.direction
                            font.pixelSize: 16
                            font.weight: Font.Medium
                            font.strikeout: row.d.cancelled
                            color: row.d.cancelled ? page.textTertiaryColor : page.textColor
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        RowLayout {
                            spacing: 6
                            Layout.preferredHeight: 20
                            Layout.fillWidth: true
                            Label {
                                text: Qt.formatTime(new Date(row.d.plannedTime), "HH:mm")
                                font.pixelSize: 14
                                color: page.textSecondaryColor
                            }
                            Repeater {
                                model: row.statuses
                                Rectangle {
                                    id: status
                                    required property var modelData
                                    implicitWidth: statusLabel.implicitWidth + 16
                                    implicitHeight: 20
                                    radius: 6
                                    color: modelData.alert ? page.t.errorContainer
                                         : row.isNext ? page.chipFillNext : page.chipFill
                                    Label {
                                        id: statusLabel
                                        anchors.centerIn: parent
                                        text: status.modelData.text
                                        font.pixelSize: 12
                                        font.weight: Font.Medium
                                        color: status.modelData.alert ? page.t.contentOnErrorContainer : page.textSecondaryColor
                                    }
                                }
                            }
                            Item { Layout.fillWidth: true }
                        }
                    }
                    ColumnLayout {
                        Layout.preferredWidth: Math.min(100, Math.max(72, platform.implicitWidth))
                        Layout.alignment: Qt.AlignTop
                        spacing: 2
                        Label {
                            text: row.countdown
                            font.pixelSize: 20
                            font.bold: true
                            fontSizeMode: Text.HorizontalFit
                            minimumPixelSize: 14
                            horizontalAlignment: Text.AlignRight
                            color: row.d.cancelled ? page.textTertiaryColor
                                 : row.late ? page.errorColor
                                 : (row.isNext || row.minutes === 0) ? page.primaryColor : page.textColor
                            Layout.fillWidth: true
                        }
                        Label {
                            id: platform
                            visible: !!row.d.platform
                            text: row.d.platform ? qsTr("platform %1").arg(row.d.platform) : ""
                            font.pixelSize: 12
                            color: row.isNext ? page.textSecondaryColor : page.textTertiaryColor
                            horizontalAlignment: Text.AlignRight
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }
            }
        }
    ]
}
