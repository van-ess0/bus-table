import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

AppPage {
    id: page
    title: qsTr("About")

    pageContent: Flickable {
        anchors.fill: parent
        id: flick
        contentHeight: page.glassy ? column.height + 24 + 32 + page.clearTop + page.clearBottom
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
            Card {
                Layout.topMargin: 24
                Layout.fillWidth: true
                implicitHeight: linkRows.implicitHeight
                host: page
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
            Card {
                Layout.topMargin: 16
                Layout.fillWidth: true
                implicitHeight: licenseRow.implicitHeight
                host: page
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

        // iOS: the brand, then grouped rows, as in Settings.
        ColumnLayout {
            id: column
            visible: page.glassy
            y: page.clearTop + 24
            width: parent.width
            spacing: 28
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                AppMark {
                    size: 88
                    Layout.alignment: Qt.AlignHCenter
                }
                Label {
                    text: qsTr("Bus Table")
                    Layout.topMargin: 8
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    color: page.ios.label
                    font.pixelSize: page.ios.title2
                    font.weight: Font.DemiBold
                }
                Label {
                    text: qsTr("Version %1").arg(Qt.application.version)
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    color: page.ios.labelSecondary
                    font.pixelSize: page.ios.subheadline
                }
            }
            IosSection {
                Layout.fillWidth: true
                footer: qsTr("Many cities are served through Transitous. Map and stop information \u00a9 OpenStreetMap contributors.")
                IosRow {
                    title: qsTr("Transitous data sources")
                    subtitle: "transitous.org"
                    accessory: "external"
                    onClicked: Qt.openUrlExternally("https://transitous.org/sources/")
                }
                IosRow {
                    title: qsTr("OpenStreetMap copyright")
                    subtitle: "openstreetmap.org"
                    accessory: "external"
                    onClicked: Qt.openUrlExternally("https://www.openstreetmap.org/copyright")
                }
                IosRow {
                    title: qsTr("Source code on GitHub")
                    subtitle: "github.com/van-ess0/bus-table"
                    accessory: "external"
                    onClicked: Qt.openUrlExternally("https://github.com/van-ess0/bus-table")
                }
            }
            IosSection {
                Layout.fillWidth: true
                footer: qsTr("Bus Table is free software under the MIT license. Transit data belongs to its providers.")
                IosRow {
                    title: qsTr("Licenses")
                    onClicked: page.StackView.view.push(Qt.resolvedUrl("LicensesPage.qml"))
                }
            }
        }
    }
}
