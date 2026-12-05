pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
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

    component ConfigField: TextField {
        required property var modelData
    }

    property var values: ({})
    property string message: ""
    property bool failed: false
    Component.onCompleted: values = Store.settings(providerId)

    function save() {
        const result = {}
        for (let i = 0; i < fields.count; i++) {
            const input = fields.itemAt(i) as ConfigField
            result[input.modelData.key] = input.modelData.secret ? input.text : input.text.trim()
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
            anchors.fill: parent
            contentHeight: form.height + 32 + page.clearTop + page.clearBottom
            clip: !page.glassy
            ColumnLayout {
                id: form
                x: 16
                y: 16 + page.clearTop
                width: parent.width - 32
                spacing: 16
                Label {
                    text: page.driver && page.driver.info.help ? page.driver.info.help : ""
                    visible: text !== ""
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
                Button {
                    visible: !!page.driver && !!page.driver.info.help && /^https:/.test(page.driver.info.website)
                    text: qsTr("Open registration page")
                    onClicked: Qt.openUrlExternally(page.driver.info.website)
                }
                Repeater {
                    id: fields
                    model: page.driver ? page.driver.info.configFields : []
                    ConfigField {
                        Layout.fillWidth: true
                        placeholderText: modelData.label
                        text: page.values[modelData.key] || ""
                        echoMode: modelData.secret ? TextInput.Password : TextInput.Normal
                        inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                    }
                }
                Label {
                    text: Store.encrypted() ? qsTr("The account is stored encrypted on this device.")
                      : qsTr("The account is stored unencrypted on this device. Use a password you do not use anywhere else.")
                    visible: !!page.driver && page.driver.info.configFields.length > 0
                    opacity: 0.7
                    font.pixelSize: 12
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
                Button {
                    text: qsTr("Save")
                    highlighted: true
                    enabled: !request.busy
                    onClicked: page.save()
                }
                BusyIndicator {
                    running: request.busy
                    visible: running
                    Layout.alignment: Qt.AlignHCenter
                }
                Label {
                    text: page.message
                    visible: text !== ""
                    color: page.failed ? page.errorColor : page.palette.text
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
            }
        }
    ]
}
