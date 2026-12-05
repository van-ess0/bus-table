pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

// The licenses of the app and of what is built into it.
AppPage {
    id: page
    title: qsTr("Licenses")

    // Set by main.cpp.
    // qmllint disable unqualified
    readonly property var paragraphs: legalTexts.split("\n\n")
    // qmllint enable unqualified

    pageContent: ListView {
        anchors.fill: parent
        anchors.margins: 16
        topMargin: page.clearTop
        bottomMargin: page.clearBottom
        clip: !page.glassy
        spacing: 12
        model: page.paragraphs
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
