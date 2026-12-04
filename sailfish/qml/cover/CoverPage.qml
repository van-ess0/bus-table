import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"

// The next departures of the stop last on screen.
CoverBackground {
    id: cover

    property var board
    readonly property bool shown: status === Cover.Active

    onShownChanged: if (shown && board.stop) board.refresh()

    Timer {
        interval: 60000
        repeat: true
        running: cover.shown && cover.board.stop !== null
        onTriggered: cover.board.refresh()
    }

    Column {
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: Theme.paddingMedium
        }
        spacing: Theme.paddingSmall

        Label {
            width: parent.width
            truncationMode: TruncationMode.Fade
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.highlightColor
            text: cover.board.stop ? cover.board.stop.name : qsTr("Bus Table")
        }

        Repeater {
            model: cover.board.visibleDepartures.slice(0, 4)
            Item {
                width: parent.width
                height: badge.height
                LineBadge {
                    id: badge
                    line: modelData.line
                    mode: modelData.mode
                }
                Label {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    font.pixelSize: Theme.fontSizeSmall
                    text: cover.board.countdown(modelData)
                }
            }
        }
    }

    CoverActionList {
        enabled: cover.board.stop !== null
        CoverAction {
            iconSource: "image://theme/icon-cover-refresh"
            onTriggered: cover.board.refresh()
        }
    }
}
