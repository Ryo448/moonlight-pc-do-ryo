import QtQuick 2.0
import QtQuick.Controls 2.2
import "Velvet.js" as Velvet

Menu {
    property var initiator
    width: 242
    padding: 6

    background: Rectangle {
        radius: 14
        color: Velvet.raised
        border.color: Velvet.outline
    }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 120 }
    }

    onOpened: {
        // If the initiating object currently has keyboard focus,
        // give focus to the first visible and enabled menu item
        if (initiator && (initiator.activeFocus || initiator.focus)) {
            for (var i = 0; i < count; i++) {
                var item = itemAt(i)
                if (item.visible && item.enabled) {
                    item.forceActiveFocus(Qt.TabFocusReason)
                    break
                }
            }
        }
    }
}
