import QtQuick 2.6
import Sailfish.Silica 1.0
import "../../../core/store.js" as Store
import "../../../core/registry.js" as Registry

Page {
    id: page

    property var stops: []

    function reload() { stops = Store.stops() }

    function cityName(provider) {
        var driver = Registry.get(provider)
        return driver ? driver.info.name : provider
    }

    function remove(provider, id) {
        app.board.forget(provider, id)
        Store.removeStop(provider, id)
        reload()
    }

    onStatusChanged: if (status === PageStatus.Activating) reload()
    Component.onCompleted: reload()

    SilicaListView {
        anchors.fill: parent
        model: page.stops
        header: PageHeader { title: qsTr("My stops") }

        PullDownMenu {
            MenuItem {
                text: qsTr("About")
                onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
            }
            MenuItem {
                text: qsTr("Cities")
                onClicked: pageStack.push(Qt.resolvedUrl("CitiesPage.qml"))
            }
            MenuItem {
                text: qsTr("Add stop")
                onClicked: pageStack.push(Qt.resolvedUrl("AddStopPage.qml"))
            }
        }

        delegate: ListItem {
            id: item
            contentHeight: Theme.itemSizeMedium
            onClicked: pageStack.push(Qt.resolvedUrl("TimetablePage.qml"), { stop: modelData })

            menu: Component {
                ContextMenu {
                    MenuItem {
                        text: qsTr("Remove")
                        onClicked: {
                            var provider = modelData.provider
                            var id = modelData.id
                            item.remorseAction(qsTr("Removing"), function () { page.remove(provider, id) })
                        }
                    }
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                Label {
                    width: parent.width
                    truncationMode: TruncationMode.Fade
                    color: item.highlighted ? Theme.highlightColor : Theme.primaryColor
                    text: modelData.name
                }
                Label {
                    width: parent.width
                    truncationMode: TruncationMode.Fade
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: item.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                    text: modelData.lines.length
                          ? page.cityName(modelData.provider) + " · " + modelData.lines.join(", ")
                          : page.cityName(modelData.provider)
                }
            }
        }

        ViewPlaceholder {
            enabled: page.stops.length === 0
            text: qsTr("No stops yet")
            hintText: qsTr("Pull down to add one")
        }

        VerticalScrollDecorator { }
    }
}
