import QtQuick 2.6
import Sailfish.Silica 1.0
import "components"
import "cover"
import "pages"
import "../../core/store.js" as Store

ApplicationWindow {
    id: app

    // The stop on screen, or last on screen; the cover shows it too.
    property alias board: board

    // Handed over before any page asks for an account. Set by main.cpp.
    readonly property bool accountsReady: {
        Store.useVault(secureVault)
        return true
    }

    Board { id: board }

    initialPage: Component { StopsPage { } }
    cover: Component { CoverPage { board: app.board } }
    allowedOrientations: defaultAllowedOrientations
}
