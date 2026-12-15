import QtQuick 2.0
import QtQuick.Controls 2.2
import "Velvet.js" as Velvet

MenuItem {
    id: action
    // Ensure focus can't be given to an invisible item
    enabled: visible
    height: visible ? implicitHeight : 0
    focusPolicy: visible ? Qt.TabFocus : Qt.NoFocus

    background: Rectangle {
        radius: 8
        color: action.down ? Velvet.wine : action.highlighted ? Velvet.hover : "transparent"
        border.width: action.visualFocus ? 1 : 0
        border.color: Velvet.focus
    }

    onTriggered: {
        // We must close the context menu first or
        // it can steal focus from any dialogs that
        // onTriggered may spawn.
        menu.close()
    }

    Keys.onReturnPressed: {
        triggered()
    }

    Keys.onEnterPressed: {
        triggered()
    }

    Keys.onEscapePressed: {
        menu.close()
    }
}
