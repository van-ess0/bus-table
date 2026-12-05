import QtQuick 2.6
import Sailfish.Silica 1.0
import "../../../core"
import "../../../core/store.js" as Store
import "../../../core/registry.js" as Registry
import "../../../core/transit.js" as Transit

// The form is generated from the driver's configFields.
Page {
    id: page

    property string providerId
    readonly property var driver: Registry.get(providerId)
    property var values: ({})
    property string message: ""
    property bool failed: false

    Component.onCompleted: values = Store.settings(providerId)

    function save() {
        var result = {}
        for (var i = 0; i < fields.count; i++) {
            var input = fields.itemAt(i)
            result[input.spec.key] = input.spec.secret ? input.text : input.text.trim()
        }
        // Closes the keyboard, so that the result below is visible.
        page.focus = true
        failed = !Store.saveSettings(providerId, result)
        if (failed) {
            message = qsTr("The account could not be stored securely, so it was not saved.")
            return
        }
        message = qsTr("Saved. Checking the account…")
        var provider = providerId
        request.start(function (done) {
            return Transit.checkSettings(provider, result, done)
        }, function (error) {
            page.failed = !!error
            page.message = error ? qsTr("Saved, but the check failed: %1").arg(error.message)
                                 : qsTr("Saved. The account works.")
        })
    }

    TransitRequest { id: request }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: form.height + Theme.paddingLarge

        Column {
            id: form
            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader { title: page.driver ? page.driver.info.name : "" }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                visible: text !== ""
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryHighlightColor
                text: page.driver && page.driver.info.help ? page.driver.info.help : ""
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                preferredWidth: Theme.buttonWidthLarge
                visible: !!page.driver && !!page.driver.info.help && /^https:/.test(page.driver.info.website)
                text: qsTr("Open registration page")
                onClicked: Qt.openUrlExternally(page.driver.info.website)
            }

            Repeater {
                id: fields
                model: page.driver ? page.driver.info.configFields : []
                TextField {
                    property var spec: modelData
                    width: form.width
                    label: spec.label
                    placeholderText: spec.label
                    text: page.values[spec.key] || ""
                    echoMode: spec.secret ? TextInput.Password : TextInput.Normal
                    inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                    EnterKey.iconSource: "image://theme/icon-m-enter-close"
                    EnterKey.onClicked: focus = false
                }
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                visible: fields.count > 0
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
                text: Store.encrypted() ? qsTr("The account is stored encrypted on this device.")
                      : qsTr("The account is stored unencrypted on this device. Use a password you do not use anywhere else.")
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Save")
                enabled: !request.busy
                onClicked: page.save()
            }

            BusyIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                size: BusyIndicatorSize.Medium
                running: request.busy
                visible: running
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                visible: text !== ""
                wrapMode: Text.Wrap
                color: page.failed ? Theme.errorColor : Theme.highlightColor
                text: page.message
            }
        }

        VerticalScrollDecorator { }
    }
}
