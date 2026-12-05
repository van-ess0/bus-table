import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../../../core/registry.js" as Registry

// The next departures of the stop last on screen.
CoverBackground {
    id: cover

    property var board
    readonly property bool shown: status === Cover.Active

    function update() {
        board.count()
        if (board.stop)
            board.refresh()
    }

    onShownChanged: if (shown) update()
    Component.onCompleted: board.count()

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

    // Required next to the data by some providers.
    Label {
        anchors {
            bottom: parent.bottom
            bottomMargin: Theme.itemSizeSmall
            left: parent.left
            right: parent.right
            margins: Theme.paddingMedium
        }
        visible: cover.board.stop !== null
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        font.pixelSize: Theme.fontSizeTiny * 0.8
        color: Theme.secondaryColor
        text: {
            var driver = cover.board.stop ? Registry.get(cover.board.stop.provider) : null
            return driver ? driver.info.attribution : ""
        }
    }

    // With one saved stop there is nothing to move on to.
    CoverActionList {
        enabled: cover.board.saved > 1
        CoverAction {
            iconSource: "image://theme/icon-cover-refresh"
            onTriggered: cover.board.stop ? cover.board.refresh() : cover.board.next()
        }
        CoverAction {
            iconSource: "image://theme/icon-cover-next"
            onTriggered: cover.board.next()
        }
    }

    CoverActionList {
        enabled: cover.board.saved <= 1 && (cover.board.saved === 1 || cover.board.stop !== null)
        CoverAction {
            iconSource: "image://theme/icon-cover-refresh"
            onTriggered: cover.board.stop ? cover.board.refresh() : cover.board.next()
        }
    }
}
