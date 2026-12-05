pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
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
    function reload() { stops = Store.stops() }

    StackView.onActivating: reload()
    Component.onCompleted: reload()

    ToolButton {
        visible: page.showActions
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
        visible: page.showActions
        contentItem: Item {
            implicitWidth: 44
            implicitHeight: 44
            CityIcon {
                anchors.centerIn: parent
                width: 24
                height: width
                color: Qt.platform.os === "ios" ? "#007aff" : "white"
            }
        }
        Accessible.name: qsTr("Cities")
        onClicked: page.StackView.view.push(Qt.resolvedUrl("CitiesPage.qml"))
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
        ListView {
            anchors.fill: parent
            model: page.stops
            clip: !page.glassy
            topMargin: page.clearTop
            bottomMargin: page.clearBottom + (page.glassy ? 84 : 0)
            delegate: ItemDelegate {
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
                                var driver = Registry.get(row.modelData.provider)
                                var city = driver ? driver.info.name : row.modelData.provider
                                return row.modelData.lines.length ? city + " · " + row.modelData.lines.join(", ") : city
                            }
                            opacity: 0.6
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                    ToolButton {
                        text: "×"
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
        Label {
            anchors.centerIn: parent
            width: parent.width - 48
            visible: page.stops.length === 0
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: qsTr("No stops yet. Add one to see its departures.")
        },
        RoundButton {
            visible: !page.glassy
            anchors { right: parent.right; bottom: parent.bottom; margins: 20 }
            width: 64
            height: 64
            text: "+"
            font.pixelSize: 28
            highlighted: true
            Accessible.name: qsTr("Add stop")
            onClicked: page.addRequested()
        },
        Dialog {
            id: removeDialog
            property var stop
            anchors.centerIn: parent
            width: parent.width - 48
            modal: true
            title: qsTr("Remove stop?")
            standardButtons: Dialog.Ok | Dialog.Cancel
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                text: removeDialog.stop ? removeDialog.stop.name : ""
            }
            onAccepted: {
                Store.removeStop(stop.provider, stop.id)
                page.reload()
                page.removed(stop)
            }
        }
    ]
}
