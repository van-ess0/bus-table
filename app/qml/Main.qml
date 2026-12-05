import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import "../../core/store.js" as Store

ApplicationWindow {
    id: window
    width: 400
    height: 800
    visible: true
    title: "Bus Table"
    // On iOS drawn to the edges of the screen, under the status bar and the home
    // indicator; the pages keep clear of those themselves (SafeArea). Elsewhere
    // the window keeps its usual padding by the safe area.
    readonly property bool edgeToEdge: Qt.platform.os === "ios"
    flags: edgeToEdge ? (Qt.Window | Qt.ExpandedClientAreaHint | Qt.NoTitleBarBackgroundHint) : Qt.Window
    // The window pads its content by the safe area unless told not to.
    Binding { target: window; property: "topPadding"; value: 0; when: window.edgeToEdge }
    Binding { target: window; property: "bottomPadding"; value: 0; when: window.edgeToEdge }
    Binding { target: window; property: "leftPadding"; value: 0; when: window.edgeToEdge }
    Binding { target: window; property: "rightPadding"; value: 0; when: window.edgeToEdge }
    Material.theme: Material.System
    Material.accent: Material.Teal

    // Handed over before any page asks for an account, and shared with the home
    // screen widgets. Set by main.cpp.
    // qmllint disable unqualified
    readonly property bool accountsReady: {
        Store.useVault(secureVault)
        Store.shareWithWidgets()
        return true
    }
    // qmllint enable unqualified

    // Wide enough for the list and a timetable side by side: tablets, and
    // foldable phones when open. It changes while the app runs.
    readonly property bool wide: width >= 600
    // The list pane's width, and so where the dividing line falls. The list
    // stays narrow to give the timetable the room, and never takes more than
    // half. No API says whether a foldable is half open (the iPhone Duo reports
    // the same screen open and half open), so the line is not centred on the
    // hinge.
    readonly property int split: wide ? Math.min(380, Math.round(width / 2)) : width
    // The stop whose timetable is in the right pane, or null.
    property var shown: null
    // Whether the user chose it, rather than the app filling an empty pane.
    property bool chosen: false

    function same(a, b) { return !!a && !!b && a.provider === b.provider && a.id === b.id }

    function timetable(view, stop, operation) {
        const page = view.push(Qt.resolvedUrl("TimetablePage.qml"), { stop: stop }, operation) as TimetablePage
        // The window's own buttons cover the right end of the bar beside the list.
        page.trailingInset = Qt.binding(() => window.wide && view === detail ? sideItem.inset : 0)
        page.refreshInStrip = Qt.binding(() => sideItem.strip && (!window.wide || view === detail))
        page.changed.connect(function () {
            if (window.same(window.shown, page.stop))
                window.shown = page.stop
            stopList.reload()
        })
    }

    function showBeside(stop, byUser) {
        chosen = byUser
        if (same(shown, stop) && detail.depth > 0)
            return
        shown = stop
        detail.clear(StackView.Immediate)
        timetable(detail, stop, StackView.Immediate)
    }

    function clearBeside() {
        shown = null
        chosen = false
        detail.clear(StackView.Immediate)
    }

    // Opens a saved stop, from the list or from the page that added it.
    function open(stop) {
        stack.pop(null, wide ? StackView.PopTransition : StackView.Immediate)
        if (wide) {
            stopList.reload()
            showBeside(stop, true)
        } else {
            timetable(stack, stop, StackView.PushTransition)
        }
    }

    // Shows the About or the Cities page. The window's buttons stay in reach
    // while it is open, so a page already in the stack is returned to instead of
    // being opened again.
    function visit(file, matches) {
        const open = stack.find(matches)
        if (!open)
            stack.push(Qt.resolvedUrl(file))
        else if (open !== stack.currentItem)
            stack.pop(open)
    }

    // An empty right pane shows the first stop.
    function fill() {
        const saved = Store.stops()
        if (wide && shown === null && saved.length > 0)
            showBeside(saved[0], false)
    }

    // Folding and unfolding moves the timetable on screen between the layouts.
    function arrange() {
        const top = stack.currentItem as TimetablePage
        if (wide) {
            if (top) {
                const stop = top.stop
                stack.pop(null, StackView.Immediate)
                showBeside(stop, true)
            }
            fill()
        } else {
            if (chosen && stack.depth === 1)
                timetable(stack, shown, StackView.Immediate)
            clearBeside()
        }
    }

    onWideChanged: arrange()
    Component.onCompleted: fill()

    Item {
        anchors.fill: parent
        focus: true

        // Android's back button and gesture arrive as a key. Left unaccepted
        // (on the first page) the system leaves the app.
        Keys.onPressed: (event) => event.accepted = event.key === Qt.Key_Back && stack.depth > 1
        Keys.onReleased: (event) => {
            if (event.key === Qt.Key_Back && stack.depth > 1) {
                event.accepted = true
                stack.pop()
            }
        }

        // All pages; on a wide screen the left pane, without timetables.
        StackView {
            id: stack
            width: window.split
            height: parent.height
            clip: true
            focus: true
            initialItem: StopsPage {
                id: stopList
                showActions: !window.wide && !sideItem.strip
                selected: window.shown
                onOpened: (stop) => window.open(stop)
                onRemoved: (stop) => {
                    if (window.same(window.shown, stop)) {
                        window.clearBeside()
                        window.fill()
                    }
                }
                onAddRequested: {
                    const page = stack.push(Qt.resolvedUrl("AddStopPage.qml")) as AddStopPage
                    page.added.connect((stop) => window.open(stop))
                }
            }
        }

        Rectangle {
            visible: window.wide
            x: stack.width
            width: 1
            height: parent.height
            color: window.palette.mid
        }

        StackView {
            id: detail
            visible: window.wide
            x: stack.width + 1
            width: parent.width - x
            height: parent.height
            clip: true
        }

        // A bar for the buttons while the right pane has no page to bring one.
        // Their white would not show on the bare pane; iOS draws them blue.
        ToolBar {
            visible: window.wide && detail.depth === 0 && !stopList.glassy
            x: detail.x
            width: detail.width
            height: stopList.barContentHeight
        }

        // Refresh, About and Cities. With a strip at the right of the screen (the
        // status area of a foldable) they go in it, under the clock and signal
        // icons: About at the top, Cities in the middle, Refresh by the thumb.
        // Otherwise, with two panes, they are in the bar of the right pane.
        Item {
            id: sideItem
            visible: strip || window.wide
            x: window.wide ? detail.x : 0
            width: window.wide ? detail.width : window.width
            height: parent.height
            readonly property bool strip: SafeArea.margins.right >= 40
            readonly property real stripWidth: SafeArea.margins.right
            // The page the buttons act on.
            readonly property var front: window.wide ? detail.currentItem : stack.currentItem
            readonly property real button: 64
            // The status icons are centred 48 points from the right edge, a little
            // left of the middle of the strip.
            readonly property real stripX: width - 48 - stripWidth / 2
            // White on the toolbar of the Material style; the native style's blue.
            Material.foreground: Qt.platform.os === "ios" ? "#007aff" : "white"

            ToolButton {
                id: aboutButton
                x: sideItem.strip ? sideItem.stripX
                                  : citiesButton.x - width
                y: sideItem.strip ? 176 : sideItem.SafeArea.margins.top
                width: sideItem.strip ? sideItem.stripWidth : implicitWidth
                height: sideItem.strip ? sideItem.button : stopList.barContentHeight
                contentItem: Item {
                    implicitWidth: 44
                    implicitHeight: 44
                    SymbolIcon {
                        anchors.centerIn: parent
                        kind: "info"
                        width: sideItem.strip ? 34 : 24
                        height: width
                    }
                }
                Accessible.name: qsTr("About")
                onClicked: window.visit("AboutPage.qml", (item) => item instanceof AboutPage)
            }
            ToolButton {
                id: citiesButton
                x: sideItem.strip ? sideItem.stripX
                                  : sideItem.width - sideItem.SafeArea.margins.right - width
                y: sideItem.strip ? (sideItem.height - height) / 2 : aboutButton.y
                width: sideItem.strip ? sideItem.stripWidth : implicitWidth
                height: aboutButton.height
                contentItem: Item {
                    implicitWidth: 44
                    implicitHeight: 44
                    CityIcon {
                        anchors.centerIn: parent
                        width: sideItem.strip ? 34 : 24
                        height: width
                        color: sideItem.Material.foreground
                    }
                }
                font.pixelSize: sideItem.strip ? 34 : 24
                Accessible.name: qsTr("Cities")
                onClicked: window.visit("CitiesPage.qml", (item) => item instanceof CitiesPage)
            }
            ToolButton {
                id: refreshButton
                visible: sideItem.strip && typeof sideItem.front?.refresh === "function"
                x: sideItem.stripX
                y: sideItem.height - sideItem.SafeArea.margins.bottom - height - 24
                width: sideItem.stripWidth
                height: sideItem.button
                contentItem: Item {
                    implicitWidth: 44
                    implicitHeight: 44
                    SymbolIcon {
                        anchors.centerIn: parent
                        kind: "refresh"
                        width: sideItem.strip ? 34 : 24
                        height: width
                    }
                }
                Accessible.name: qsTr("Refresh")
                onClicked: sideItem.front.refresh()
            }
            readonly property real inset: strip ? 0 : aboutButton.width + citiesButton.width
        }

        // Swiping in from the left edge goes back, as on iOS.
        Item {
            id: backEdge
            z: 10
            width: 28
            height: parent.height
            enabled: stack.depth > 1
            DragHandler {
                id: backDrag
                target: null
                xAxis.enabled: true
                yAxis.enabled: false
                onActiveChanged: {
                    if (!active && centroid.position.x - centroid.pressPosition.x > 70 && stack.depth > 1)
                        stack.pop()
                }
            }
        }

        Label {
            anchors.centerIn: detail
            width: detail.width - 48
            visible: window.wide && window.shown === null
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            opacity: 0.7
            text: qsTr("Choose a stop to see its departures.")
        }
    }
}
