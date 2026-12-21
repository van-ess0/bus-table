pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// One button per license. The text itself is the next page.
AppPage {
    id: page
    title: qsTr("Licenses")

    // Set by main.cpp: id -> license text.
    // qmllint disable unqualified
    function textOf(id) {
        return legalTexts && legalTexts[id] ? legalTexts[id] : ""
    }
    // qmllint enable unqualified

    readonly property var licenses: [
        { id: "mit", title: qsTr("MIT License"), detail: qsTr("This app") },
        { id: "lgpl", title: qsTr("GNU LGPL version 3"), detail: qsTr("Qt") },
        { id: "gpl", title: qsTr("GNU GPL version 3"), detail: qsTr("Included with the LGPL") },
        { id: "apache", title: qsTr("Apache License 2.0"), detail: qsTr("OpenSSL, AndroidX and LLVM") },
        { id: "notices", title: qsTr("Third-party notices"), detail: qsTr("What each build contains") }
    ]

    // The licenses whose text this build has.
    readonly property var available: licenses.filter(l => textOf(l.id) !== "")

    function openLicense(license) {
        page.StackView.view.push(Qt.resolvedUrl("LicenseTextPage.qml"), {
            title: license.title,
            body: page.textOf(license.id)
        })
    }

    pageContent: Item {
        anchors.fill: parent

        // Android: one card of rows.
        Flickable {
            id: flick
            anchors.fill: parent
            visible: !page.glassy
            contentWidth: width
            contentHeight: card.height + 16 + 24 + page.clearBottom
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            Rectangle {
                id: card
                x: (flick.width - width) / 2
                y: 16
                width: Math.min(flick.width - 32, 560)
                height: rows.implicitHeight
                radius: 12
                color: page.surfaceColor
                border.width: page.t.dark ? 0 : 1
                border.color: page.dividerColor
                clip: true
                Column {
                    id: rows
                    width: parent.width
                    Repeater {
                        model: page.available
                        delegate: NavRow {
                            id: navRow
                            required property var modelData
                            required property int index
                            host: page
                            width: rows.width
                            title: navRow.modelData.title
                            detail: navRow.modelData.detail
                            showDivider: navRow.index < page.available.length - 1
                            onClicked: page.openLicense(navRow.modelData)
                        }
                    }
                }
            }
        }

        // iOS: unchanged.
        ListView {
            anchors.fill: parent
            visible: page.glassy
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            clip: !page.glassy
            topMargin: page.clearTop + 8
            bottomMargin: page.clearBottom
            spacing: 8
            model: page.licenses
            delegate: Button {
                id: row
                required property var modelData
                width: ListView.view.width
                visible: page.textOf(modelData.id) !== ""
                height: visible ? implicitHeight : 0
                onClicked: page.openLicense(modelData)
                contentItem: ColumnLayout {
                    spacing: 0
                    Label {
                        text: row.modelData.title
                        font.pixelSize: 16
                        color: row.palette.buttonText
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Label {
                        text: row.modelData.detail
                        opacity: 0.7
                        font.pixelSize: 13
                        color: row.palette.buttonText
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }
}
