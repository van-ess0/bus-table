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
    // The stop whose timetable is in the right pane, or null.
    property var shown: null
    // Whether the user chose it, rather than the app filling an empty pane.
    property bool chosen: false

    function same(a, b) { return !!a && !!b && a.provider === b.provider && a.id === b.id }

    function timetable(view, stop, operation) {
        const page = view.push(Qt.resolvedUrl("TimetablePage.qml"), { stop: stop }, operation) as TimetablePage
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
            width: window.wide ? Math.round(parent.width < 900 ? parent.width / 2 : 380) : parent.width
            height: parent.height
            clip: true
            focus: true
            initialItem: StopsPage {
                id: stopList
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
            color: Material.dividerColor
        }

        StackView {
            id: detail
            visible: window.wide
            x: stack.width + 1
            width: parent.width - x
            height: parent.height
            clip: true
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
