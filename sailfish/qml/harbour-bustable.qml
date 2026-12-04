import QtQuick 2.6
import Sailfish.Silica 1.0
import "components"
import "cover"
import "pages"

ApplicationWindow {
    id: app

    // The stop on screen, or last on screen; the cover shows it too.
    property alias board: board

    Board { id: board }

    initialPage: Component { StopsPage { } }
    cover: Component { CoverPage { board: app.board } }
    allowedOrientations: defaultAllowedOrientations
}
