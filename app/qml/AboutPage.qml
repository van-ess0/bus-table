pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

// The licenses of the app and of what is built into it.
AppPage {
    id: page
    title: qsTr("About")

    // Set by main.cpp.
    // qmllint disable unqualified
    readonly property var paragraphs: legalTexts.split("\n\n")
    // qmllint enable unqualified

    pageContent: ListView {
        anchors.fill: parent
        anchors.margins: 16
        clip: true
        spacing: 12
        model: page.paragraphs
        header: Column {
            width: ListView.view.width
            bottomPadding: 12
            spacing: 4
            Label { text: qsTr("Bus Table %1").arg(Qt.application.version); font.pixelSize: 18 }
            Button {
                text: qsTr("Source code on GitHub")
                flat: true
                onClicked: Qt.openUrlExternally("https://github.com/van-ess0/bus-table")
            }
        }
        delegate: Label {
            required property string modelData
            width: ListView.view.width
            // The files are wrapped for editors; let the page do the wrapping.
            text: modelData.replace(/^#+ /, "").replace(/\n(?!- )/g, " ")
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            font.pixelSize: 12
        }
    }
}
