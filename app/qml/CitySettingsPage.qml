pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material
import "../../core"
import "../../core/store.js" as Store
import "../../core/registry.js" as Registry
import "../../core/transit.js" as Transit

// The form is generated from the driver's configFields.
AppPage {
    id: page
    property string providerId
    readonly property var driver: Registry.get(providerId)
    title: driver ? driver.info.name : ""

    // The driver's help is an intro line and then lines "N. text"; shown as steps.
    readonly property string help: driver && driver.info.help ? driver.info.help : ""
    readonly property var helpLines: help.split("\n")
    readonly property var steps: helpLines.filter(l => /^\d+\.\s/.test(l)).map(l => l.replace(/^\d+\.\s+/, ""))
    readonly property string intro: steps.length === 0 ? help
        : helpLines.filter(l => !/^\d+\.\s/.test(l)).join("\n").trim()

    component ConfigField: TextField {
        id: field
        required property var modelData
        property bool reveal: false
        readonly property bool floating: activeFocus || text.length > 0
        implicitHeight: 60
        topPadding: 24
        bottomPadding: 8
        leftPadding: 16
        rightPadding: modelData.secret ? 64 : 16
        verticalAlignment: TextInput.AlignBottom
        font.pixelSize: 16
        color: page.textColor
        selectByMouse: true
        Accessible.name: modelData.label
        background: Rectangle {
            radius: 12
            color: page.surfaceColor
            border.width: field.activeFocus ? 2 : 1
            border.color: field.activeFocus ? page.primaryColor : page.t.outline
        }
        Label {
            x: 16
            y: field.floating ? 8 : (field.height - height) / 2
            width: field.width - 32 - (field.modelData.secret ? 48 : 0)
            text: field.modelData.label
            elide: Text.ElideRight
            font.pixelSize: field.floating ? 12 : 14
            font.weight: field.floating ? Font.Medium : Font.Normal
            color: field.activeFocus ? page.primaryColor : page.textSecondaryColor
            Accessible.ignored: true
            Behavior on y { NumberAnimation { duration: 120 } }
            Behavior on font.pixelSize { NumberAnimation { duration: 120 } }
            Behavior on color { ColorAnimation { duration: 120 } }
        }
        IconButton {
            visible: field.modelData.secret
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            kind: field.reveal ? "eye-off" : "eye"
            iconColor: page.textSecondaryColor
            Accessible.name: field.reveal ? qsTr("Hide") : qsTr("Show")
            onClicked: field.reveal = !field.reveal
        }
    }

    // A row of the iOS form: the name on the left, the value on the right.
    component IosField: Item {
        id: iosField
        required property var modelData
        property alias text: input.text
        property bool reveal: false
        // The names share a column, so that the values line up.
        readonly property real labelWidth: Math.round(width * 0.4)
        signal accepted
        width: parent ? parent.width : implicitWidth
        implicitHeight: 44
        TextField {
            id: input
            anchors.fill: parent
            leftPadding: 16 + iosField.labelWidth
            rightPadding: iosField.modelData.secret ? 44 : 16
            topPadding: 0
            bottomPadding: 0
            verticalAlignment: TextInput.AlignVCenter
            font.pixelSize: page.ios.body
            color: page.ios.label
            placeholderTextColor: page.ios.labelTertiary
            palette.highlight: page.ios.tint
            selectByMouse: true
            echoMode: iosField.modelData.secret && !iosField.reveal ? TextInput.Password : TextInput.Normal
            inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                | (iosField.modelData.secret ? Qt.ImhSensitiveData : 0)
            EnterKey.type: Qt.EnterKeyDone
            Accessible.name: iosField.modelData.label
            background: null
            onAccepted: iosField.accepted()
        }
        Label {
            x: 16
            width: iosField.labelWidth - 8
            height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: iosField.modelData.label
            elide: Text.ElideRight
            font.pixelSize: page.ios.body
            color: page.ios.label
            Accessible.ignored: true
        }
        Item {
            visible: iosField.modelData.secret
            x: parent.width - width
            width: 44
            height: 44
            y: (parent.height - height) / 2
            Accessible.role: Accessible.Button
            Accessible.name: iosField.reveal ? qsTr("Hide") : qsTr("Show")
            Accessible.onPressAction: iosField.reveal = !iosField.reveal
            SymbolIcon {
                anchors.centerIn: parent
                width: 22
                height: 22
                kind: iosField.reveal ? "eye-off" : "eye"
                color: page.ios.labelSecondary
            }
            TapHandler { onTapped: iosField.reveal = !iosField.reveal }
        }
        Rectangle {
            visible: !iosField.Positioner.isLastItem
            x: 16
            width: parent.width - 16
            height: 0.5
            anchors.bottom: parent.bottom
            color: page.dividerColor
        }
    }

    property var values: ({})
    property string message: ""
    property bool failed: false
    Component.onCompleted: values = Store.settings(providerId)
    // Scrolls the result into view.
    onMessageChanged: Qt.callLater(function () {
        flick.contentY = Math.max(0, flick.contentHeight - flick.height)
    })

    function save() {
        const result = {}
        for (let i = 0; i < (glassy ? iosFields : fields).count; i++) {
            if (glassy) {
                const row = iosFields.itemAt(i) as IosField
                result[row.modelData.key] = row.modelData.secret ? row.text : row.text.trim()
            } else {
                const input = fields.itemAt(i) as ConfigField
                result[input.modelData.key] = input.modelData.secret ? input.text : input.text.trim()
            }
        }
        // Closes the keyboard, so that the result below is visible.
        page.forceActiveFocus()
        Qt.inputMethod.hide() // qmllint disable missing-property
        failed = !Store.saveSettings(providerId, result)
        if (failed) {
            message = qsTr("The account could not be stored securely, so it was not saved.")
            return
        }
        message = qsTr("Saved. Checking the account\u2026")
        var provider = providerId
        request.start(function (done) {
            return Transit.checkSettings(provider, result, done)
        }, function (error) {
            page.failed = !!error
            page.message = error ? qsTr("Saved, but the check failed: %1").arg(error.message)
                                 : qsTr("Saved. The account works.")
        })
    }

    pageContent: [
        TransitRequest { id: request },
        Flickable {
            id: flick
            anchors.fill: parent
            contentHeight: form.height + 32 + page.clearTop + page.clearBottom + 24
            clip: !page.glassy
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}
            ColumnLayout {
                id: form
                // iOS: the sections inset themselves.
                x: page.glassy ? 0 : Math.max(16, (parent.width - 560) / 2)
                y: 16 + page.clearTop
                width: page.glassy ? parent.width : Math.min(parent.width - 32, 560)
                spacing: 16
                // Android: cards and outlined fields.
                ColumnLayout {
                    visible: !page.glassy
                    Layout.fillWidth: true
                    spacing: 16
                    Card {
                        visible: page.help !== ""
                        Layout.fillWidth: true
                        implicitHeight: card.implicitHeight + 32
                        host: page
                        ColumnLayout {
                            id: card
                            x: 16
                            y: 16
                            width: parent.width - 32
                            spacing: 12
                            Label {
                                visible: page.intro !== ""
                                text: page.intro
                                textFormat: Text.PlainText
                                wrapMode: Text.Wrap
                                font.pixelSize: 16
                                lineHeight: 1.4
                                color: page.textColor
                                Layout.fillWidth: true
                                Layout.bottomMargin: 4
                            }
                            Repeater {
                                model: page.steps
                                RowLayout {
                                    id: step
                                    required property int index
                                    required property string modelData
                                    spacing: 12
                                    Layout.fillWidth: true
                                    Rectangle {
                                        Layout.preferredWidth: 24
                                        Layout.preferredHeight: 24
                                        Layout.alignment: Qt.AlignTop
                                        Layout.topMargin: 1
                                        radius: 12
                                        color: page.t.primaryContainer
                                        Label {
                                            anchors.centerIn: parent
                                            text: step.index + 1
                                            font.pixelSize: 12
                                            font.weight: Font.Bold
                                            color: page.t.contentOnPrimaryContainer
                                        }
                                    }
                                    Label {
                                        text: step.modelData
                                        textFormat: Text.PlainText
                                        wrapMode: Text.Wrap
                                        font.pixelSize: 16
                                        lineHeight: 1.4
                                        color: page.textColor
                                        Layout.fillWidth: true
                                        Layout.alignment: Qt.AlignTop
                                    }
                                }
                            }
                            AppButton {
                                visible: !!page.driver && !!page.driver.info.help && /^https:/.test(page.driver.info.website)
                                kind: "tonal"
                                text: qsTr("Open registration page")
                                Layout.fillWidth: true
                                Layout.topMargin: 4
                                onClicked: Qt.openUrlExternally(page.driver.info.website)
                            }
                        }
                    }
                    Repeater {
                        id: fields
                        model: page.driver ? page.driver.info.configFields : []
                        ConfigField {
                            Layout.fillWidth: true
                            text: page.values[modelData.key] || ""
                            echoMode: modelData.secret && !reveal ? TextInput.Password : TextInput.Normal
                            inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                                | (modelData.secret ? Qt.ImhSensitiveData : 0)
                            EnterKey.type: Qt.EnterKeyDone
                            onAccepted: if (!request.busy) page.save()
                        }
                    }
                    RowLayout {
                        visible: !!page.driver && page.driver.info.configFields.length > 0
                        spacing: 8
                        Layout.leftMargin: 4
                        Layout.rightMargin: 4
                        SymbolIcon {
                            kind: Store.encrypted() ? "lock" : "warning"
                            color: Store.encrypted() ? page.textTertiaryColor : page.textSecondaryColor
                            Layout.preferredWidth: 16
                            Layout.preferredHeight: 16
                            Layout.alignment: Qt.AlignTop
                        }
                        Label {
                            text: Store.encrypted() ? qsTr("The account is stored encrypted on this device.")
                              : qsTr("The account is stored unencrypted on this device. Use a password you do not use anywhere else.")
                            color: Store.encrypted() ? page.textTertiaryColor : page.textSecondaryColor
                            font.pixelSize: 12
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }
                    }
                    AppButton {
                        kind: "primary"
                        text: request.busy ? "" : qsTr("Save")
                        implicitHeight: 48
                        opacity: request.busy ? 0.7 : 1
                        Layout.fillWidth: true
                        Layout.topMargin: 8
                        // Not disabled while busy, which would grey the fill.
                        onClicked: if (!request.busy) page.save()
                        BusyIndicator {
                            anchors.centerIn: parent
                            width: 24
                            height: 24
                            running: request.busy
                            visible: running
                            Material.accent: page.t.contentOnPrimary
                        }
                    }
                    Rectangle {
                        id: banner
                        readonly property bool checking: !page.failed && request.busy
                        readonly property color ink: page.failed ? page.t.contentOnErrorContainer
                            : checking ? page.textColor : page.t.contentOnPrimaryContainer
                        opacity: page.message !== "" ? 1 : 0
                        visible: opacity > 0
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        implicitHeight: bannerRow.implicitHeight + 24
                        radius: 12
                        color: page.failed ? page.t.errorContainer
                            : checking ? page.surfaceVariantColor : page.t.primaryContainer
                        Accessible.role: Accessible.AlertMessage
                        Accessible.name: page.message
                        RowLayout {
                            id: bannerRow
                            x: 12
                            y: 12
                            width: parent.width - 24
                            spacing: 12
                            BusyIndicator {
                                visible: banner.checking
                                running: visible
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                                Layout.alignment: Qt.AlignTop
                                padding: 0
                                Material.accent: banner.ink
                            }
                            SymbolIcon {
                                visible: !banner.checking
                                kind: page.failed ? "warning" : "check"
                                color: banner.ink
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                                Layout.alignment: Qt.AlignTop
                            }
                            Label {
                                text: page.message
                                wrapMode: Text.Wrap
                                font.pixelSize: 14
                                lineHeight: 1.35
                                color: banner.ink
                                Layout.fillWidth: true
                            }
                        }
                    }
                }
                // iOS: a grouped form in the manner of Settings.
                ColumnLayout {
                    visible: page.glassy
                    Layout.fillWidth: true
                    spacing: 24
                    IosSection {
                        visible: page.help !== ""
                        Layout.fillWidth: true
                        // A section's own inset is the page's; this one has no extra.
                        header: qsTr("How to get an account")
                        ColumnLayout {
                            width: parent.width
                            spacing: 12
                            Label {
                                visible: page.intro !== ""
                                text: page.intro
                                textFormat: Text.PlainText
                                wrapMode: Text.Wrap
                                font.pixelSize: page.ios.subheadline
                                lineHeight: 1.25
                                color: page.textColor
                                Layout.fillWidth: true
                                Layout.margins: 16
                                Layout.bottomMargin: 0
                            }
                            Repeater {
                                model: page.steps
                                RowLayout {
                                    id: iosStep
                                    required property int index
                                    required property string modelData
                                    spacing: 12
                                    Layout.fillWidth: true
                                    Layout.leftMargin: 16
                                    Layout.rightMargin: 16
                                    Rectangle {
                                        Layout.preferredWidth: 22
                                        Layout.preferredHeight: 22
                                        Layout.alignment: Qt.AlignTop
                                        radius: 11
                                        color: page.ios.tint
                                        Label {
                                            anchors.centerIn: parent
                                            text: iosStep.index + 1
                                            font.pixelSize: page.ios.footnote
                                            font.weight: Font.DemiBold
                                            color: page.ios.contentOnTint
                                        }
                                    }
                                    Label {
                                        text: iosStep.modelData
                                        textFormat: Text.PlainText
                                        wrapMode: Text.Wrap
                                        font.pixelSize: page.ios.subheadline
                                        lineHeight: 1.25
                                        color: page.textColor
                                        Layout.fillWidth: true
                                        Layout.alignment: Qt.AlignTop
                                    }
                                }
                            }
                            Item {
                                visible: openRegistration.visible
                                Layout.fillWidth: true
                                implicitHeight: 4
                            }
                            IosRow {
                                id: openRegistration
                                visible: !!page.driver && !!page.driver.info.help && /^https:/.test(page.driver.info.website)
                                Layout.fillWidth: true
                                first: false
                                last: true
                                title: qsTr("Open registration page")
                                accessory: "external"
                                onClicked: Qt.openUrlExternally(page.driver.info.website)
                                // A line above, where the row is not the first of the group.
                                Rectangle {
                                    width: parent.width
                                    height: 0.5
                                    color: page.dividerColor
                                }
                            }
                        }
                    }
                    IosSection {
                        visible: !!page.driver && page.driver.info.configFields.length > 0
                        Layout.fillWidth: true
                        footer: Store.encrypted() ? qsTr("The account is stored encrypted on this device.")
                          : qsTr("The account is stored unencrypted on this device. Use a password you do not use anywhere else.")
                        Repeater {
                            id: iosFields
                            model: page.driver ? page.driver.info.configFields : []
                            IosField {
                                text: page.values[modelData.key] || ""
                                onAccepted: if (!request.busy) page.save()
                            }
                        }
                    }
                    AppButton {
                        kind: "primary"
                        text: request.busy ? "" : qsTr("Save")
                        opacity: request.busy ? 0.7 : (down ? 0.6 : 1)
                        Layout.fillWidth: true
                        Layout.leftMargin: page.ios.groupInset
                        Layout.rightMargin: page.ios.groupInset
                        // Not disabled while busy, which would grey the fill.
                        onClicked: if (!request.busy) page.save()
                        BusyIndicator {
                            anchors.centerIn: parent
                            width: 22
                            height: 22
                            running: request.busy
                            visible: running
                            palette.dark: page.ios.contentOnTint
                        }
                    }
                    // What became of the save: a line under the button, no card.
                    RowLayout {
                        id: iosBanner
                        readonly property bool checking: !page.failed && request.busy
                        readonly property color ink: page.failed ? page.ios.destructiveText
                            : checking ? page.ios.labelSecondary : page.ios.green
                        opacity: page.message !== "" ? 1 : 0
                        visible: opacity > 0
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                        spacing: 8
                        Layout.fillWidth: true
                        Layout.leftMargin: 32
                        Layout.rightMargin: 32
                        Layout.topMargin: -8
                        Accessible.role: Accessible.AlertMessage
                        Accessible.name: page.message
                        BusyIndicator {
                            visible: iosBanner.checking
                            running: visible
                            Layout.preferredWidth: 16
                            Layout.preferredHeight: 16
                            Layout.alignment: Qt.AlignTop
                            padding: 0
                        }
                        SymbolIcon {
                            visible: !iosBanner.checking
                            kind: page.failed ? "warning" : "check"
                            color: iosBanner.ink
                            Layout.preferredWidth: 16
                            Layout.preferredHeight: 16
                            Layout.alignment: Qt.AlignTop
                        }
                        Label {
                            text: page.message
                            wrapMode: Text.Wrap
                            font.pixelSize: page.ios.footnote
                            color: iosBanner.ink
                            Layout.fillWidth: true
                            Accessible.ignored: true
                        }
                    }
                }
            }
        }
    ]
}
