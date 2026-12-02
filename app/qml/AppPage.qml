import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: page
    default property alias actions: actionRow.data
    property alias pageContent: holder.data

    header: ToolBar {
        RowLayout {
            anchors.fill: parent
            ToolButton {
                visible: page.StackView.index > 0
                text: "←"
                font.pixelSize: 22
                Accessible.name: qsTr("Back")
                onClicked: page.StackView.view.pop()
            }
            Label {
                text: page.title
                font.pixelSize: 18
                elide: Text.ElideRight
                leftPadding: page.StackView.index > 0 ? 0 : 16
                Layout.fillWidth: true
            }
            Row { id: actionRow }
        }
    }

    Item { id: holder; anchors.fill: parent }
}
