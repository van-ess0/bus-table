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
        contentItem: Item {
            implicitWidth: 44
            implicitHeight: 44
            CityIcon {
                anchors.centerIn: parent
                width: 24
                height: width
                color: "#007aff"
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
        visible: page.glassy
        backdrop: page.backdrop
        anchors { right: parent.right; bottom: parent.bottom; margins: 20 }
        anchors.bottomMargin: 20 + page.clearBottom
        text: "+"
        accessibleName: qsTr("Add stop")
        onClicked: page.addRequested()
    }

    pageContent: [
        Component {
            id: iosRow
            ItemDelegate {
                id: row
                required property var modelData
                width: ListView.view.width
                highlighted: !!page.selected && page.selected.provider === modelData.provider
                             && page.selected.id === modelData.id
                onClicked: page.opened(modelData)
                contentItem: RowLayout {
                    ColumnLayout {
                        Layout.fillWidth: true
                        Label {
                            text: row.modelData.name
                            font.pixelSize: 16
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Label {
                            text: {
                                var city = page.cityOf(row.modelData)
                                return row.modelData.lines.length ? city + " \u00b7 " + row.modelData.lines.join(", ") : city
                            }
                            opacity: 0.6
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                    ToolButton {
                        text: "\u00d7"
                        font.pixelSize: 22
                        Accessible.name: qsTr("Remove stop")
                        onClicked: {
                            removeDialog.stop = row.modelData
                            removeDialog.open()
                        }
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
                                        color: arow.highlighted ? (page.t.dark ? "#2B4643" : "#C9E3DF")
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
                leftMargin: page.glassy ? 0 : 12
                rightMargin: page.glassy ? 0 : 12
            }
            visible: page.stops.length > 0
            model: page.stops
            clip: !page.glassy
            spacing: page.glassy ? 0 : -1
            topMargin: page.glassy ? page.clearTop : 12 + page.clearTop
            bottomMargin: page.clearBottom + (page.glassy ? 84 : 88)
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
        Label {
            anchors.centerIn: parent
            width: parent.width - 48
            visible: page.stops.length === 0 && page.glassy
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: qsTr("No stops yet. Add one to see its departures.")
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
            visible: !page.glassy && (shown || opacity > 0)
            opacity: shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 12 }
            anchors.bottomMargin: 12 + page.clearBottom
            height: 48
            radius: 8
            color: page.t.dark ? "#DDE5E3" : "#2B3231"
            readonly property color ink: page.t.dark ? "#1A2220" : "#F2F6F5"
            Timer {
                id: undoTimer
                interval: 6000
                onTriggered: undo.shown = false
            }
            Label {
                anchors { left: parent.left; leftMargin: 16; right: undoButton.left; verticalCenter: parent.verticalCenter }
                text: qsTr("Stop removed")
                color: undo.ink
                font.pixelSize: 14
                elide: Text.ElideRight
            }
            AppButton {
                id: undoButton
                anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                kind: "text"
                text: qsTr("Undo")
                contentItem: Label {
                    text: undoButton.text
                    font.pixelSize: 14
                    font.weight: Font.Medium
                    color: page.t.dark ? "#00796B" : "#80CBC4"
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
            width: Math.min(parent.width - 48, 320)
            modal: true
            padding: 24
            topPadding: 0
            title: qsTr("Remove stop?")
            standardButtons: Dialog.Ok | Dialog.Cancel
            Material.elevation: 6
            background: Rectangle {
                radius: 28
                color: page.t.surface
            }
            Overlay.modal: Rectangle { color: page.t.scrim }
            header: Label {
                text: removeDialog.title
                font.pixelSize: 20
                font.weight: Font.Medium
                color: page.t.text
                elide: Text.ElideRight
                leftPadding: 24
                rightPadding: 24
                topPadding: 24
                bottomPadding: 16
            }
            footer: DialogButtonBox {
                alignment: Qt.AlignRight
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
                               ? page.t.error : page.t.primary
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
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    color: page.t.text
                    text: removeDialog.stop ? removeDialog.stop.name : ""
                }
                Label {
                    width: parent.width
                    wrapMode: Text.Wrap
                    font.pixelSize: 14
                    color: page.t.textSecondary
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
