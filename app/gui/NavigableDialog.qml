import QtQuick 2.0
import QtQuick.Controls 2.5
import "Velvet.js" as Velvet

Dialog {
    modal: true
    anchors.centerIn: Overlay.overlay
    padding: 20

    Overlay.modal: Rectangle {
        color: "#AA120E13"
    }

    background: Rectangle {
        radius: 20
        color: Velvet.raised
        border.color: Velvet.outline
    }

    onClosed: {
        // We must force focus back to the last item. If we don't,
        // gamepad and keyboard navigation will break after a
        // dialog appears.
        stackView.forceActiveFocus()
    }
}
