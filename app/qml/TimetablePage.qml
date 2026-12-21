pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import "../../core"
import "../../core/store.js" as Store
import "../../core/transit.js" as Transit

AppPage {
    id: page
    property var stop
    // The saved stop changed: its line filter.
    signal changed
    title: stop.name
    plainBackground: true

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

    // Departures are counted down on the device, so the server is asked
    // rarely: coming back to the page inside this time shows what it has.
    // The Refresh button and pulling down always ask.
    readonly property int freshFor: 120000
    onInFrontChanged: if (inFront && (Date.now() - updated > freshFor || message !== "")) refresh()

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
        padding: 0
        implicitWidth: 44
        implicitHeight: 44
        background: IosBarCircle { }
        contentItem: Item {
            implicitWidth: 44
            implicitHeight: 44
            SymbolIcon {
                id: refreshIcon
                anchors.centerIn: parent
                kind: "refresh"
                width: 24
                height: width
                RotationAnimator {
                    target: refreshIcon
                    from: 0
                    to: -360 // the arrow of the icon runs counter-clockwise
                    duration: 900
                    easing.type: Easing.Linear
                    loops: Animation.Infinite
                    running: request.busy && refreshIcon.visible
                    onRunningChanged: if (!running) refreshIcon.rotation = 0
                }
            }
        }
        Accessible.name: qsTr("Refresh")
        onClicked: page.refresh()
    }

    pageContent: [
        TransitRequest { id: request },
        Timer { interval: page.freshFor; repeat: true; running: page.inFront; onTriggered: page.refresh() },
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
            Item {
                id: iosChipRow
                visible: page.glassy && (page.lines.length > 1 || page.selected.length > 0)
                Layout.fillWidth: true
                Layout.preferredHeight: 45
                Flickable {
                    id: iosChipFlick
                    anchors.fill: parent
                    anchors.bottomMargin: 1
                    leftMargin: 16
                    rightMargin: 16
                    contentWidth: iosChips.width
                    contentHeight: height
                    clip: true
                    flickableDirection: Flickable.HorizontalFlick
                    boundsBehavior: Flickable.StopAtBounds
                    Row {
                        id: iosChips
                        spacing: 8
                        Repeater {
                            model: page.lines
                            IosChip {
                                required property string modelData
                                text: modelData
                                selected: page.selected.indexOf(modelData) !== -1
                                onClicked: page.toggle(modelData)
                            }
                        }
                    }
                }
                // More chips to the right.
                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 1
                    width: 24
                    enabled: false
                    visible: iosChipFlick.contentX + iosChipFlick.width
                             < iosChipFlick.contentWidth + iosChipFlick.rightMargin - 1
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Qt.rgba(page.bgColor.r, page.bgColor.g, page.bgColor.b, 0) }
                        GradientStop { position: 1; color: page.bgColor }
                    }
                }
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 0.5
                    color: page.dividerColor
                }
            }
            ErrorBanner {
                visible: !page.glassy && text !== ""
                text: page.message
            }
            Rectangle {
                id: iosBanner
                visible: page.glassy && page.message !== ""
                Layout.fillWidth: true
                Layout.margins: 16
                Layout.topMargin: 8
                Layout.bottomMargin: 4
                implicitHeight: Math.max(48, bannerRow.implicitHeight + 24)
                radius: 12
                color: page.ios.destructiveSoft
                Accessible.role: Accessible.AlertMessage
                Accessible.name: page.message
                RowLayout {
                    id: bannerRow
                    x: 12
                    y: 12
                    width: parent.width - 24
                    spacing: 12
                    SymbolIcon {
                        kind: "warning"
                        color: page.ios.destructiveText
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20
                        Layout.alignment: Qt.AlignVCenter
                    }
                    Label {
                        text: page.message
                        wrapMode: Text.Wrap
                        font.pixelSize: page.ios.subheadline
                        color: page.ios.label
                        Layout.fillWidth: true
                        Accessible.ignored: true
                    }
                    Item {
                        Layout.preferredWidth: retry.implicitWidth + 8
                        Layout.preferredHeight: 44
                        Layout.topMargin: -12
                        Layout.bottomMargin: -12
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Retry")
                        Accessible.onPressAction: page.refresh()
                        Label {
                            id: retry
                            anchors.centerIn: parent
                            text: qsTr("Retry")
                            font.pixelSize: page.ios.subheadline
                            font.weight: Font.DemiBold
                            color: page.ios.tint
                        }
                        TapHandler { onTapped: page.refresh() }
                    }
                }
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
                }
                // Pulling down: a spinner just above the first row.
                BusyIndicator {
                    visible: page.glassy && list.dragging && list.pull > 0
                    running: visible
                    width: 24
                    height: 24
                    y: list.pull - height - 12
                    anchors.horizontalCenter: parent.horizontalCenter
                    opacity: Math.min(1, list.pull / list.pullEnough)
                    Accessible.ignored: true
                }
                // First load, on iOS.
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height * 0.4 - height / 2
                    spacing: 12
                    visible: page.glassy && page.departures.length === 0 && request.busy
                             && page.message === "" && !page.filteredOut
                    BusyIndicator {
                        anchors.horizontalCenter: parent.horizontalCenter
                        running: parent.visible
                        width: 32
                        height: 32
                    }
                    Label {
                        text: qsTr("Loading departures")
                        font.pixelSize: page.ios.subheadline
                        color: page.ios.labelSecondary
                    }
                }
                ColumnLayout {
                    anchors.centerIn: parent
                    width: parent.width - 48
                    spacing: 12
                    visible: page.glassy && list.count === 0
                             && (page.filteredOut || (!request.busy && page.message === ""))
                    SymbolIcon {
                        kind: "stop"
                        color: page.ios.labelTertiary
                        Layout.preferredWidth: 56
                        Layout.preferredHeight: 56
                        Layout.alignment: Qt.AlignHCenter
                    }
                    Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        font.pixelSize: page.ios.body
                        color: page.ios.labelSecondary
                        text: page.filteredOut
                              ? qsTr("No upcoming departures for the selected lines: %1").arg(page.selected.join(", "))
                              : qsTr("No upcoming departures")
                    }
                    AppButton {
                        visible: page.filteredOut
                        kind: "tonal"
                        text: qsTr("Show all lines")
                        Layout.alignment: Qt.AlignHCenter
                        onClicked: page.select([])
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
                                color: page.t.surfaceVariant
                            }
                            Rectangle {
                                x: 84
                                y: 14
                                width: 168
                                height: 14
                                radius: 4
                                color: page.t.surfaceVariant
                            }
                            Rectangle {
                                x: 84
                                y: 34
                                width: 96
                                height: 12
                                radius: 4
                                color: page.t.surfaceVariant
                            }
                            Rectangle {
                                x: parent.width - 16 - width
                                y: 14
                                width: 48
                                height: 20
                                radius: 4
                                color: page.t.surfaceVariant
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
                implicitHeight: (page.glassy ? 0.5 : 1) + attribution.implicitHeight
                Rectangle {
                    width: parent.width
                    height: page.glassy ? 0.5 : 1
                    color: page.dividerColor
                }
                AttributionLabel {
                    id: attribution
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    providerId: page.stop.provider
                    suffix: page.updated ? " · " + qsTr("updated %1").arg(Qt.formatTime(new Date(page.updated), "HH:mm:ss")) : ""
                    font.pixelSize: 12
                    color: page.glassy ? (link ? page.ios.tint : page.ios.labelSecondary) : page.textTertiaryColor
                    padding: 12
                }
            }
        },
        Component {
            id: legacyRow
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
                // The line under the direction: the planned time, then what is
                // not as planned. Each has the color of how much it matters.
                readonly property var details: {
                    var list = [{ text: Qt.formatTime(new Date(d.plannedTime), "HH:mm"), color: page.ios.labelSecondary, bold: false }]
                    if (d.cancelled)
                        list.push({ text: qsTr("cancelled"), color: page.ios.destructiveText, bold: true })
                    else if (d.delayMinutes !== 0)
                        list.push({ text: (d.delayMinutes > 0 ? "+" : "") + d.delayMinutes + " min",
                                    color: d.delayMinutes > 2 ? page.ios.destructiveText : page.ios.labelSecondary,
                                    bold: d.delayMinutes > 2 })
                    if (!d.realtime)
                        list.push({ text: qsTr("scheduled"), color: page.ios.labelSecondary, bold: false })
                    if (d.platform)
                        list.push({ text: qsTr("platform %1").arg(d.platform), color: page.ios.labelSecondary, bold: false })
                    return list
                }
                width: ListView.view.width
                implicitHeight: Math.max(64, implicitContentHeight + 24)
                topPadding: 12
                bottomPadding: 12
                leftPadding: 16
                rightPadding: 16
                hoverEnabled: false
                Accessible.name: d.line + " " + d.direction + ", " + countdown
                                 + (d.cancelled ? ", " + qsTr("cancelled") : "")
                // The rows are not buttons: no pressed state.
                background: Rectangle {
                    color: "transparent"
                    Rectangle {
                        visible: row.index !== row.ListView.view.count - 1
                        x: 84
                        y: parent.height - height
                        width: parent.width - 84
                        height: 0.5
                        color: page.dividerColor
                    }
                }
                contentItem: RowLayout {
                    spacing: 12
                    LineBadge {
                        text: row.d.line
                        fill: Transit.modeColor(row.d.mode)
                        dimmed: row.d.cancelled
                        radius: 7
                        Layout.alignment: Qt.AlignTop
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignTop
                        spacing: 2
                        Label {
                            text: row.d.direction
                            font.pixelSize: page.ios.body
                            font.strikeout: row.d.cancelled
                            color: row.d.cancelled ? page.ios.labelSecondary : page.ios.label
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Flow {
                            spacing: 4
                            Layout.fillWidth: true
                            Repeater {
                                model: row.details
                                Row {
                                    id: part
                                    required property var modelData
                                    required property int index
                                    spacing: 4
                                    Label {
                                        visible: part.index > 0
                                        text: "·"
                                        font.pixelSize: page.ios.footnote
                                        color: page.ios.labelSecondary
                                    }
                                    Label {
                                        text: part.modelData.text
                                        font.pixelSize: page.ios.footnote
                                        font.weight: part.modelData.bold ? Font.DemiBold : Font.Normal
                                        color: part.modelData.color
                                    }
                                }
                            }
                        }
                    }
                    Label {
                        text: row.countdown
                        font.pixelSize: 20
                        font.weight: Font.DemiBold
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 13
                        horizontalAlignment: Text.AlignRight
                        color: row.d.cancelled ? page.ios.labelSecondary
                             : row.late ? page.ios.destructiveText
                             : (row.isNext || row.minutes === 0) ? page.ios.tint : page.ios.label
                        Layout.preferredWidth: 64
                        Layout.alignment: Qt.AlignTop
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
                    color: row.isNext ? page.t.nextRow : "transparent"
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
                                         : row.isNext ? page.t.nextTag : page.t.surfaceVariant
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
