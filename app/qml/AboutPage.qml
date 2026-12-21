import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

AppPage {
    id: page
    title: qsTr("About")

    pageContent: Flickable {
        anchors.fill: parent
        id: flick
        contentHeight: page.glassy ? column.height + 32 + page.clearTop + page.clearBottom
                                   : modern.height + 32 + 24 + page.clearBottom
        clip: !page.glassy
        boundsBehavior: page.glassy ? Flickable.DragAndOvershootBounds : Flickable.StopAtBounds

        // Android: brand header, link card, licenses card.
        ColumnLayout {
            id: modern
            visible: !page.glassy
            x: (flick.width - width) / 2
            y: 32
            width: Math.min(flick.width - 32, 560)
            spacing: 0

            AppMark {
                size: 112
                Layout.alignment: Qt.AlignHCenter
            }
            Label {
                Layout.topMargin: 16
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("Bus Table")
                font.pixelSize: 24
                font.weight: Font.Medium
                color: page.textColor
            }
            Label {
                Layout.topMargin: 8
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: qsTr("Version %1").arg(Qt.application.version)
                font.pixelSize: 14
                color: page.textSecondaryColor
            }
            Label {
                Layout.topMargin: 24
                Layout.fillWidth: true
                text: qsTr("Bus Table is free software under the MIT license. Transit data belongs to its providers.")
                wrapMode: Text.Wrap
                font.pixelSize: 16
                lineHeight: 1.4
                color: page.textColor
            }
            Label {
                Layout.topMargin: 12
                Layout.fillWidth: true
                text: qsTr("Many cities are served through Transitous. Map and stop information \u00a9 OpenStreetMap contributors.")
                wrapMode: Text.Wrap
                font.pixelSize: 16
                lineHeight: 1.4
                color: page.textSecondaryColor
            }
            Rectangle {
                Layout.topMargin: 24
                Layout.fillWidth: true
                implicitHeight: linkRows.implicitHeight
                radius: 12
                color: page.surfaceColor
                border.width: page.t.dark ? 0 : 1
                border.color: page.dividerColor
                clip: true
                Column {
                    id: linkRows
                    width: parent.width
                    NavRow {
                        host: page
                        width: parent.width
                        title: qsTr("Transitous data sources")
                        detail: "transitous.org"
                        leadingKind: "layers"
                        trailingKind: "open"
                        onClicked: Qt.openUrlExternally("https://transitous.org/sources/")
                    }
                    NavRow {
                        host: page
                        width: parent.width
                        title: qsTr("OpenStreetMap copyright")
                        detail: "openstreetmap.org"
                        leadingKind: "map"
                        trailingKind: "open"
                        onClicked: Qt.openUrlExternally("https://www.openstreetmap.org/copyright")
                    }
                    NavRow {
                        host: page
                        width: parent.width
                        title: qsTr("Source code on GitHub")
                        detail: "github.com/van-ess0/bus-table"
                        leadingKind: "code"
                        trailingKind: "open"
                        showDivider: false
                        onClicked: Qt.openUrlExternally("https://github.com/van-ess0/bus-table")
                    }
                }
            }
            Rectangle {
                Layout.topMargin: 16
                Layout.fillWidth: true
                implicitHeight: licenseRow.implicitHeight
                radius: 12
                color: page.surfaceColor
                border.width: page.t.dark ? 0 : 1
                border.color: page.dividerColor
                clip: true
                NavRow {
                    id: licenseRow
                    host: page
                    width: parent.width
                    title: qsTr("Licenses")
                    leadingKind: "document"
                    showDivider: false
                    onClicked: page.StackView.view.push(Qt.resolvedUrl("LicensesPage.qml"))
                }
            }
        }

        // iOS: unchanged.
        ColumnLayout {
            id: column
            visible: page.glassy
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
