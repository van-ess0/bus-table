import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader { title: qsTr("About") }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                color: Theme.highlightColor
                text: qsTr("Bus Table %1").arg(Qt.application.version)
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                preferredWidth: Theme.buttonWidthLarge
                text: qsTr("Source code on GitHub")
                onClicked: Qt.openUrlExternally("https://github.com/van-ess0/bus-table")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.highlightColor
                text: qsTr("Bus Table is free software under the MIT license. It uses the Qt libraries of Sailfish OS. Transit data belongs to its providers.")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                text: qsTr("Many cities are served through Transitous: see transitous.org/sources for its data sources. Map and stop information © OpenStreetMap contributors, openstreetmap.org/copyright.")
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                preferredWidth: Theme.buttonWidthLarge
                text: qsTr("Licenses")
                onClicked: pageStack.push(Qt.resolvedUrl("LicensesPage.qml"))
            }
        }

        VerticalScrollDecorator { }
    }
}
