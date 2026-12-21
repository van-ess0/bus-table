pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material
import "../../core/store.js" as Store
import "../../core/registry.js" as Registry

AppPage {
    id: page
    title: qsTr("My stops")
    largeTitle: glassy
    scroller: list

    property var stops: []
    // The stop shown beside the list, on wide screens.
    property var selected: null
    signal opened(var stop)
    signal removed(var stop)
    signal addRequested
    // Off while the window shows them elsewhere, beside the timetable.
    property bool showActions: true
    // In the narrow left pane of the wide layout: the empty state drops its picture.
    property bool compact: false
    function cityOf(stop) {
        var driver = Registry.get(stop.provider)
        return driver ? driver.info.name : stop.provider
    }
    function reload() { stops = Store.stops() }
    // Removes a stop at once, keeping it to put back.
    function removeWithUndo(stop, index) {
        Store.removeStop(stop.provider, stop.id)
        undo.stop = stop
        undo.index = index
        undo.shown = true
        undoTimer.restart()
        reload()
        removed(stop)
    }

    StackView.onActivating: reload()
    Component.onCompleted: reload()

    ToolButton {
        visible: page.showActions && page.glassy
        padding: 0
        implicitWidth: 44
        implicitHeight: 44
        background: IosBarCircle { }
        contentItem: Item {
            implicitWidth: 44
            implicitHeight: 44
            SymbolIcon {
                anchors.centerIn: parent
                kind: "info"
                width: 24
                height: width
            }
        }
        Accessible.name: qsTr("About")
        onClicked: page.StackView.view.push(Qt.resolvedUrl("AboutPage.qml"))
    }
    ToolButton {
        visible: page.showActions && page.glassy
        padding: 0
        implicitWidth: 44
        implicitHeight: 44
        background: IosBarCircle { }
        contentItem: Item {
            implicitWidth: 44
            implicitHeight: 44
            SymbolIcon {
                anchors.centerIn: parent
                kind: "cities"
                width: 24
                height: width
            }
        }
        Accessible.name: qsTr("Cities")
        onClicked: page.StackView.view.push(Qt.resolvedUrl("CitiesPage.qml"))
    }
    IconButton {
        visible: page.showActions && !page.glassy
        kind: "info"
        iconColor: page.t.text
        Accessible.name: qsTr("About")
        onClicked: page.StackView.view.push(Qt.resolvedUrl("AboutPage.qml"))
    }
    IconButton {
        visible: page.showActions && !page.glassy
        kind: "cities"
        iconColor: page.t.text
        Accessible.name: qsTr("Cities")
        onClicked: page.StackView.view.push(Qt.resolvedUrl("CitiesPage.qml"))
    }
    Item {
        visible: !page.glassy
        width: 4
        height: 1
    }

    overlays: GlassButton {
        visible: page.glassy && page.stops.length > 0
        backdrop: page.backdrop
        anchors { right: parent.right; bottom: parent.bottom; margins: page.ios.groupInset }
        anchors.bottomMargin: page.ios.groupInset + page.clearBottom + (undo.shown ? 64 : 0)
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        kind: "add"
        accessibleName: qsTr("Add stop")
        onClicked: page.addRequested()
    }

    pageContent: [
        Component {
            id: iosRow
            // Swiped to the left far enough, the row goes and the page offers to undo.
            Item {
                id: holder
                required property var modelData
                required property int index
                readonly property bool first: index === 0
                readonly property bool last: index === ListView.view.count - 1
                width: ListView.view.width
                height: Math.max(64, row.implicitHeight)
                clip: true

                Rectangle {
                    anchors.fill: parent
                    visible: row.x !== 0
                    color: page.ios.destructive
                    topRightRadius: holder.first ? page.ios.groupRadius : 0
                    bottomRightRadius: holder.last ? page.ios.groupRadius : 0
                    Column {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 88
                        spacing: 2
                        SymbolIcon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 22
                            height: 22
                            kind: "delete"
                            color: page.ios.contentOnTint
                        }
                        Label {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: qsTr("Delete")
                            font.pixelSize: page.ios.footnote
                            font.weight: Font.DemiBold
                            color: page.ios.contentOnTint
                        }
                    }
                }

                SequentialAnimation {
                    id: dismiss
                    NumberAnimation {
                        target: row
                        property: "x"
                        to: -holder.width
                        duration: 140
                        easing.type: Easing.InQuad
                    }
                    NumberAnimation {
                        target: holder
                        property: "height"
                        to: 0
                        duration: 140
                        easing.type: Easing.OutQuad
                    }
                    ScriptAction { script: page.removeWithUndo(holder.modelData, holder.index) }
                }
                NumberAnimation {
                    id: snapBack
                    target: row
                    property: "x"
                    to: 0
                    duration: 160
                    easing.type: Easing.OutCubic
                }

                IosRow {
                    id: row
                    width: holder.width
                    first: holder.first
                    last: holder.last
                    title: holder.modelData.name
                    subtitle: {
                        const city = page.cityOf(holder.modelData)
                        return holder.modelData.lines.length ? city + " \u00b7 " + holder.modelData.lines.join(", ") : city
                    }
                    highlighted: !!page.selected && page.selected.provider === holder.modelData.provider
                                 && page.selected.id === holder.modelData.id
                    Accessible.name: holder.modelData.name + ", " + page.cityOf(holder.modelData)
                                     + (holder.modelData.lines.length ? ", " + holder.modelData.lines.join(", ") : "")
                    onClicked: page.opened(holder.modelData)

                    DragHandler {
                        yAxis.enabled: false
                        xAxis.minimum: -holder.width
                        xAxis.maximum: 0
                        onActiveChanged: {
                            if (active) {
                                snapBack.stop()
                            } else if (-row.x > holder.width * 0.4) {
                                dismiss.start()
                            } else {
                                snapBack.start()
                            }
                        }
                    }
                    // Without a swipe, for those who cannot make one.
                    onPressAndHold: {
                        removeDialog.stop = holder.modelData
                        removeDialog.open()
                    }
                }
            }
        },
        Component {
            id: androidRow
            // Swiped far enough in either direction, the row goes, as in Gmail,
            // and the page offers to undo it.
            Item {
                id: holder
                required property var modelData
                required property int index
                width: ListView.view.width
                height: 72
                clip: true

                Rectangle {
                    anchors.fill: parent
                    visible: arow.x !== 0
                    color: page.t.errorContainer
                    topLeftRadius: holder.index === 0 ? 12 : 0
                    topRightRadius: holder.index === 0 ? 12 : 0
                    bottomLeftRadius: holder.index === holder.ListView.view.count - 1 ? 12 : 0
                    bottomRightRadius: holder.index === holder.ListView.view.count - 1 ? 12 : 0
                    SymbolIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        x: arow.x > 0 ? 28 : parent.width - width - 28
                        width: 24
                        height: 24
                        kind: "delete"
                        color: page.t.contentOnErrorContainer
                        scale: Math.abs(arow.x) > holder.width * 0.4 ? 1.2 : 1
                        Behavior on scale { NumberAnimation { duration: 100 } }
                    }
                }

                SequentialAnimation {
                    id: dismiss
                    NumberAnimation {
                        target: arow
                        property: "x"
                        to: (arow.x > 0 ? 1 : -1) * holder.width
                        duration: 140
                        easing.type: Easing.InQuad
                    }
                    NumberAnimation {
                        target: holder
                        property: "height"
                        to: 0
                        duration: 140
                        easing.type: Easing.OutQuad
                    }
                    ScriptAction { script: page.removeWithUndo(holder.modelData, holder.index) }
                }
                NumberAnimation {
                    id: snapBack
                    target: arow
                    property: "x"
                    to: 0
                    duration: 160
                    easing.type: Easing.OutCubic
                }

                ItemDelegate {
                    id: arow
                    readonly property var chips: {
                        var all = holder.modelData.lines || []
                        var shown = all.slice(0, 3)
                        if (all.length > 3)
                            shown.push("+" + (all.length - 3))
                        return shown
                    }
                    width: holder.width
                    height: 72
                    padding: 0
                    spacing: 0
                    highlighted: !!page.selected && page.selected.provider === holder.modelData.provider
                                 && page.selected.id === holder.modelData.id
                    Accessible.name: holder.modelData.name + ", " + page.cityOf(holder.modelData)
                                     + (holder.modelData.lines.length ? ", " + holder.modelData.lines.join(", ") : "")
                    onClicked: page.opened(holder.modelData)
                    background: Rectangle {
                        readonly property color base: arow.highlighted ? page.t.selected : page.t.surface
                        color: arow.down ? Qt.tint(base, page.t.pressed) : base
                        Behavior on color { ColorAnimation { duration: arow.down ? 0 : 100 } }
                        border.width: arow.visualFocus ? 2 : 1
                        border.color: arow.visualFocus ? page.t.primary : page.t.divider
                        topLeftRadius: holder.index === 0 ? 12 : 0
                        topRightRadius: holder.index === 0 ? 12 : 0
                        bottomLeftRadius: holder.index === holder.ListView.view.count - 1 ? 12 : 0
                        bottomRightRadius: holder.index === holder.ListView.view.count - 1 ? 12 : 0
                        Rectangle {
                            visible: arow.highlighted
                            x: 1
                            y: 16
                            width: 3
                            height: arow.height - 32
                            radius: 1.5
                            color: page.t.primary
                        }
                    }
                    contentItem: RowLayout {
                        spacing: 8
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.leftMargin: 16
                            Layout.rightMargin: 16
                            spacing: 2
                            Label {
                                text: holder.modelData.name
                                font.pixelSize: 16
                                font.weight: Font.Medium
                                color: page.t.text
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            RowLayout {
                                spacing: 6
                                Layout.fillWidth: true
                                Layout.preferredHeight: 20
                                Label {
                                    text: page.cityOf(holder.modelData)
                                    font.pixelSize: 14
                                    color: page.t.textSecondary
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Repeater {
                                    model: arow.chips
                                    Rectangle {
                                        id: chip
                                        required property string modelData
                                        Layout.preferredHeight: 20
                                        Layout.preferredWidth: Math.min(56, chipLabel.implicitWidth + 12)
                                        radius: 6
                                        color: arow.highlighted ? page.t.selectedTag
                                                                : page.t.surfaceVariant
                                        Label {
                                            id: chipLabel
                                            anchors.verticalCenter: parent.verticalCenter
                                            x: 6
                                            width: chip.width - 12
                                            text: chip.modelData
                                            font.pixelSize: 12
                                            font.weight: Font.Medium
                                            color: page.t.textSecondary
                                            elide: Text.ElideRight
                                        }
                                    }
                                }
                            }
                        }
                    }

                    DragHandler {
                        yAxis.enabled: false
                        xAxis.minimum: -holder.width
                        xAxis.maximum: holder.width
                        onActiveChanged: {
                            if (active) {
                                snapBack.stop()
                            } else if (Math.abs(arow.x) > holder.width * 0.4) {
                                dismiss.start()
                            } else {
                                snapBack.start()
                            }
                        }
                    }
                    // Without a swipe, for those who cannot make one.
                    onPressAndHold: {
                        removeDialog.stop = holder.modelData
                        removeDialog.open()
                    }
                }
            }
        },
        ListView {
            id: list
            property real lastY: 0
            anchors {
                fill: parent
                leftMargin: page.glassy ? page.ios.groupInset : 12
                rightMargin: page.glassy ? page.ios.groupInset : 12
            }
            visible: page.stops.length > 0
            model: page.stops
            clip: !page.glassy
            spacing: page.glassy ? 0 : -1
            topMargin: page.glassy ? page.clearTop + page.largeTitleHeight + 8 : 12 + page.clearTop
            bottomMargin: page.clearBottom + (page.glassy ? 56 + 32 : 88)
            delegate: page.glassy ? iosRow : androidRow
            onContentYChanged: {
                if (!(contentHeight > height)) {
                    fab.extended = true
                } else if (moving && contentY - lastY > 4) {
                    fab.extended = false
                } else if (lastY - contentY > 4 || atYBeginning) {
                    fab.extended = true
                }
                lastY = contentY
            }
        },
        ColumnLayout {
            visible: page.stops.length === 0 && !page.glassy
            width: Math.min(parent.width - 48, 280)
            x: (parent.width - width) / 2
            y: parent.height * 0.4 - height / 2
            spacing: 16
            StopsEmptyArt {
                visible: !page.compact
                Layout.alignment: Qt.AlignHCenter
            }
            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.pixelSize: 16
                lineHeight: 1.4
                color: page.t.text
                text: qsTr("No stops yet. Add one to see its departures.")
            }
            AppButton {
                id: addButton
                kind: "primary"
                text: qsTr("Add stop")
                Layout.alignment: Qt.AlignHCenter
                contentItem: Row {
                    spacing: 8
                    SymbolIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        kind: "add"
                        width: 20
                        height: 20
                        color: addButton.labelColor
                    }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: addButton.text
                        font: addButton.font
                        color: addButton.labelColor
                    }
                }
                Accessible.name: qsTr("Add stop")
                onClicked: page.addRequested()
            }
        },
        ColumnLayout {
            visible: page.stops.length === 0 && page.glassy
            width: Math.min(parent.width - 48, 300)
            x: (parent.width - width) / 2
            y: parent.height * 0.4 - height / 2
            spacing: 12
            SymbolIcon {
                visible: !page.compact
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
                lineHeight: 1.25
                color: page.textSecondaryColor
                text: qsTr("No stops yet. Add one to see its departures.")
            }
            AppButton {
                kind: "primary"
                text: qsTr("Add stop")
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 8
                Layout.preferredWidth: 160
                Accessible.name: qsTr("Add stop")
                onClicked: page.addRequested()
            }
        },
        Button {
            id: fab
            property bool extended: true
            visible: !page.glassy && page.stops.length > 0
            anchors { right: parent.right; bottom: parent.bottom; rightMargin: 16 }
            anchors.bottomMargin: 16 + page.clearBottom + (undo.shown ? 64 : 0)
            Behavior on anchors.bottomMargin { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            height: 56
            width: extended ? 16 + 24 + 12 + fabLabel.implicitWidth + 20 : 56
            padding: 0
            text: qsTr("Add stop")
            font.pixelSize: 14
            font.weight: Font.Medium
            font.capitalization: Font.MixedCase
            Material.background: page.t.primaryContainer
            Material.foreground: page.t.contentOnPrimaryContainer
            Material.elevation: 3
            Material.roundedScale: Material.LargeScale
            Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            contentItem: Item {
                clip: true
                Row {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12
                    SymbolIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        kind: "add"
                        width: 24
                        height: 24
                        color: page.t.contentOnPrimaryContainer
                    }
                    Label {
                        id: fabLabel
                        anchors.verticalCenter: parent.verticalCenter
                        text: fab.text
                        font: fab.font
                        color: page.t.contentOnPrimaryContainer
                        opacity: fab.extended ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                    }
                }
            }
            Accessible.name: qsTr("Add stop")
            onClicked: page.addRequested()
        },
        Rectangle {
            id: undo
            property var stop: null
            property int index: 0
            property bool shown: false
            visible: shown || opacity > 0
            opacity: shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom
                      margins: page.glassy ? page.ios.groupInset : 12 }
            anchors.bottomMargin: (page.glassy ? page.ios.groupInset : 12) + page.clearBottom
            height: page.glassy ? 52 : 48
            radius: page.glassy ? 26 : 8
            color: page.glassy ? page.ios.toast : page.t.inverseSurface
            readonly property color ink: page.glassy ? page.ios.contentOnTint : page.t.inverseOnSurface
            Timer {
                id: undoTimer
                interval: 6000
                onTriggered: undo.shown = false
            }
            Label {
                anchors { left: parent.left; leftMargin: page.glassy ? 20 : 16; right: undoButton.left; verticalCenter: parent.verticalCenter }
                text: qsTr("Stop removed")
                color: undo.ink
                font.pixelSize: page.glassy ? page.ios.subheadline : 14
                elide: Text.ElideRight
            }
            AppButton {
                id: undoButton
                anchors { right: parent.right; rightMargin: page.glassy ? 8 : 4; verticalCenter: parent.verticalCenter }
                kind: "text"
                text: qsTr("Undo")
                contentItem: Label {
                    text: undoButton.text
                    font.pixelSize: page.glassy ? page.ios.subheadline : 14
                    font.weight: page.glassy ? Font.DemiBold : Font.Medium
                    color: page.glassy ? page.ios.toastAction : page.t.inversePrimary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked: {
                    undoTimer.stop()
                    undo.shown = false
                    Store.restoreStop(undo.stop, undo.index)
                    page.reload()
                }
            }
        },
        Dialog {
            id: removeDialog
            property var stop
            anchors.centerIn: parent
            width: page.glassy ? 270 : Math.min(parent.width - 48, 320)
            modal: true
            padding: page.glassy ? 16 : 24
            topPadding: 0
            title: qsTr("Remove stop?")
            standardButtons: Dialog.Ok | Dialog.Cancel
            Material.elevation: 6
            background: Rectangle {
                radius: page.glassy ? 14 : 28
                color: page.glassy ? page.ios.surface : page.t.surface
            }
            Overlay.modal: Rectangle { color: page.glassy ? page.ios.scrim : page.t.scrim }
            header: Label {
                text: removeDialog.title
                font.pixelSize: page.glassy ? page.ios.headline : 20
                font.weight: page.glassy ? Font.DemiBold : Font.Medium
                color: page.glassy ? page.ios.label : page.t.text
                elide: Text.ElideRight
                horizontalAlignment: page.glassy ? Text.AlignHCenter : Text.AlignLeft
                leftPadding: page.glassy ? 16 : 24
                rightPadding: page.glassy ? 16 : 24
                topPadding: page.glassy ? 20 : 24
                bottomPadding: page.glassy ? 8 : 16
            }
            footer: DialogButtonBox {
                alignment: page.glassy ? Qt.AlignHCenter : Qt.AlignRight
                spacing: 8
                leftPadding: 16
                rightPadding: 16
                topPadding: 0
                bottomPadding: 16
                background: null
                delegate: AppButton {
                    id: boxButton
                    kind: "text"
                    contentItem: Label {
                        text: boxButton.text
                        font: boxButton.font
                        color: boxButton.DialogButtonBox.buttonRole === DialogButtonBox.AcceptRole
                               ? (page.glassy ? page.ios.destructiveText : page.t.error)
                               : (page.glassy ? page.ios.tint : page.t.primary)
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
            Column {
                width: parent.width
                spacing: 4
                Label {
                    width: parent.width
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    horizontalAlignment: page.glassy ? Text.AlignHCenter : Text.AlignLeft
                    font.pixelSize: page.glassy ? page.ios.subheadline : 16
                    font.weight: page.glassy ? Font.Normal : Font.Medium
                    color: page.glassy ? page.ios.label : page.t.text
                    text: removeDialog.stop ? removeDialog.stop.name : ""
                }
                Label {
                    width: parent.width
                    wrapMode: Text.Wrap
                    horizontalAlignment: page.glassy ? Text.AlignHCenter : Text.AlignLeft
                    font.pixelSize: page.glassy ? page.ios.footnote : 14
                    color: page.glassy ? page.ios.labelSecondary : page.t.textSecondary
                    text: removeDialog.stop ? page.cityOf(removeDialog.stop) : ""
                }
            }
            onAccepted: {
                Store.removeStop(stop.provider, stop.id)
                page.reload()
                page.removed(stop)
            }
        }
    ]
}
