import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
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
    // The same colors as the pages' tokens (Tokens.qml), for the controls of the style.
    readonly property Tokens tokens: Tokens { }
    property var gesture: null
    Material.primary: tokens.primary
    Material.accent: tokens.primary
    Material.background: tokens.bg
    Material.foreground: tokens.text
    Material.roundedScale: Material.MediumScale
    color: edgeToEdge ? palette.window : tokens.bg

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
    Component.onCompleted: {
        // qmllint disable unqualified
        gesture = backGesture // set by main.cpp
        // qmllint enable unqualified
        fill()
    }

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

        // The predictive back gesture (Android 14 and later): the page shrinks and
        // follows the finger, with the page below showing behind it, and goes if
        // the gesture is completed. Elsewhere the key above does the same without
        // the drag.
        QtObject {
            id: back
            property Item page: null
            property Item below: null
            property real progress: 0   // how far the finger has gone, 0 to 1
            property real leaving: 0    // once completed: how far the page has gone off
            property int edge: 0
            readonly property bool active: page !== null

            function begin(side) {
                if (stack.depth < 2 || active)
                    return
                page = stack.currentItem
                below = stack.get(stack.depth - 2, StackView.DontLoad)
                if (below)
                    below.visible = true
                edge = side
                progress = 0
                leaving = 0
            }
            function apply() {
                if (!page)
                    return
                const w = stack.width
                const direction = edge === 1 ? -1 : 1
                page.scale = 1 - 0.1 * progress
                page.x = direction * (0.05 * w * progress + w * leaving)
                page.opacity = 1 - 0.4 * leaving
            }
            function reset() {
                if (page) {
                    page.scale = 1
                    page.x = 0
                    page.opacity = 1
                }
                if (below && stack.currentItem !== below)
                    below.visible = false
                page = null
                below = null
                progress = 0
                leaving = 0
            }
            onProgressChanged: apply()
            onLeavingChanged: apply()

            property NumberAnimation settle: NumberAnimation {
                target: back
                property: "progress"
                to: 0
                duration: 180
                easing.type: Easing.OutCubic
                onFinished: back.reset()
            }
            property NumberAnimation leave: NumberAnimation {
                target: back
                property: "leaving"
                to: 1
                duration: 180
                easing.type: Easing.InCubic
                onFinished: {
                    const done = back.page
                    back.reset()
                    if (done && stack.currentItem === done)
                        stack.pop(StackView.Immediate)
                }
            }
        }

        Binding {
            target: window.gesture
            property: "enabled"
            value: stack.depth > 1
        }

        Connections {
            target: window.gesture
            function onStarted(edge) {
                back.settle.stop()
                back.leave.stop()
                back.reset()
                back.begin(edge)
            }
            function onProgressed(progress, edge) {
                if (back.active && !back.leave.running) {
                    back.settle.stop()
                    back.progress = progress
                }
            }
            function onCancelled() {
                if (back.active && !back.leave.running)
                    back.settle.start()
            }
            function onInvoked() {
                if (!back.active)
                    back.begin(0)
                if (back.active) {
                    back.settle.stop()
                    back.leave.start()
                } else if (stack.depth > 1) {
                    stack.pop()
                }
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
                compact: window.wide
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
            color: stopList.dividerColor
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
        Rectangle {
            visible: window.wide && detail.depth === 0 && !stopList.glassy
            x: detail.x
            width: detail.width
            height: stopList.barContentHeight
            color: stopList.bgColor
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: stopList.dividerColor
            }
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
            // Android: 48 wide buttons, ending 4 from the safe edge. iOS keeps its own.
            readonly property real buttonWidth: stopList.glassy ? 44 : 48
            readonly property real edgeGap: stopList.glassy ? 0 : 4
            // The status icons are centred 48 points from the right edge, a little
            // left of the middle of the strip.
            readonly property real stripX: width - 48 - stripWidth / 2
            // The text color of the bar; the native style's blue on iOS.
            readonly property color iconColor: Qt.platform.os === "ios" ? "#007aff" : window.tokens.text

            ToolButton {
                id: aboutButton
                x: sideItem.strip ? sideItem.stripX
                                  : citiesButton.x - width
                y: sideItem.strip ? 176 : sideItem.SafeArea.margins.top
                width: sideItem.strip ? sideItem.stripWidth : sideItem.buttonWidth
                height: sideItem.strip ? sideItem.button : stopList.barContentHeight
                contentItem: Item {
                    implicitWidth: 44
                    implicitHeight: 44
                    SymbolIcon {
                        anchors.centerIn: parent
                        kind: "info"
                        width: sideItem.strip ? 28 : 24
                        height: width
                        color: sideItem.iconColor
                    }
                }
                background: Rectangle {
                    visible: !stopList.glassy
                    anchors.centerIn: parent
                    width: sideItem.strip ? 44 : 40
                    height: width
                    radius: width / 2
                    color: aboutButton.down ? window.tokens.pressed : "transparent"
                }
                Accessible.name: qsTr("About")
                onClicked: window.visit("AboutPage.qml", (item) => item instanceof AboutPage)
            }
            ToolButton {
                id: citiesButton
                x: sideItem.strip ? sideItem.stripX
                                  : sideItem.width - sideItem.SafeArea.margins.right - width
                                    - sideItem.edgeGap
                y: sideItem.strip ? (sideItem.height - height) / 2 : aboutButton.y
                width: sideItem.strip ? sideItem.stripWidth : sideItem.buttonWidth
                height: aboutButton.height
                contentItem: Item {
                    implicitWidth: 44
                    implicitHeight: 44
                    CityIcon {
                        visible: Qt.platform.os === "ios"
                        anchors.centerIn: parent
                        width: sideItem.strip ? 28 : 24
                        height: width
                        color: sideItem.iconColor
                    }
                    SymbolIcon {
                        visible: Qt.platform.os !== "ios"
                        anchors.centerIn: parent
                        kind: "cities"
                        width: sideItem.strip ? 28 : 24
                        height: width
                        color: sideItem.iconColor
                    }
                }
                background: Rectangle {
                    visible: !stopList.glassy
                    anchors.centerIn: parent
                    width: sideItem.strip ? 44 : 40
                    height: width
                    radius: width / 2
                    color: citiesButton.down ? window.tokens.pressed : "transparent"
                }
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
                        width: sideItem.strip ? 28 : 24
                        height: width
                        color: sideItem.iconColor
                    }
                }
                background: Rectangle {
                    visible: !stopList.glassy
                    anchors.centerIn: parent
                    width: sideItem.strip ? 44 : 40
                    height: width
                    radius: width / 2
                    color: refreshButton.down ? window.tokens.pressed : "transparent"
                }
                Accessible.name: qsTr("Refresh")
                onClicked: sideItem.front.refresh()
            }
            readonly property real inset: strip ? 0 : aboutButton.width + citiesButton.width + edgeGap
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
            visible: window.wide && window.shown === null && stopList.glassy
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            opacity: 0.7
            text: qsTr("Choose a stop to see its departures.")
        }

        // Below the bar: the picture and the line, centred at 45% of the room left.
        ColumnLayout {
            visible: window.wide && window.shown === null && !stopList.glassy
            width: Math.min(detail.width - 48, 280)
            x: detail.x + (detail.width - width) / 2
            y: stopList.barContentHeight + (parent.height - stopList.barContentHeight) * 0.45 - height / 2
            spacing: 12
            StopsEmptyArt {
                artScale: 0.85
                Layout.alignment: Qt.AlignHCenter
            }
            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.pixelSize: 14
                color: stopList.textSecondaryColor
                text: qsTr("Choose a stop to see its departures.")
            }
        }
    }
}
