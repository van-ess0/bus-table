import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

AppPage {
    id: page
    title: qsTr("About")

    pageContent: Flickable {
        anchors.fill: parent
        contentHeight: column.height + 32 + page.clearTop + page.clearBottom
        clip: !page.glassy
        ColumnLayout {
            id: column
            x: 16
            y: 16 + page.clearTop
            width: parent.width - 32
            spacing: 12
            Label { text: qsTr("Bus Table %1").arg(Qt.application.version); font.pixelSize: 18 }
            Label {
                text: qsTr("Bus Table is free software under the MIT license. Transit data belongs to its providers.")
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
            Label {
                text: qsTr("Many cities are served through Transitous. Map and stop information \u00a9 OpenStreetMap contributors.")
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
            Button {
                text: qsTr("Transitous data sources")
                flat: true
                onClicked: Qt.openUrlExternally("https://transitous.org/sources/")
            }
            Button {
                text: qsTr("OpenStreetMap copyright")
                flat: true
                onClicked: Qt.openUrlExternally("https://www.openstreetmap.org/copyright")
            }
            Button {
                text: qsTr("Source code on GitHub")
                flat: true
                onClicked: Qt.openUrlExternally("https://github.com/van-ess0/bus-table")
            }
            Button {
                text: qsTr("Licenses")
                onClicked: page.StackView.view.push(Qt.resolvedUrl("LicensesPage.qml"))
            }
        }
    }
}
