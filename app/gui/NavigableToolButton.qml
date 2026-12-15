import QtQuick 2.0
import QtQuick.Controls 2.2
import QtQuick.Layouts 1.3
import "Velvet.js" as Velvet

ToolButton {
    id: button
    property string iconSource
    property bool emphasized: false

    activeFocusOnTab: true
    hoverEnabled: true
    implicitWidth: 42
    implicitHeight: 42
    leftPadding: 10
    rightPadding: 10
    ToolTip.delay: 650
    ToolTip.timeout: 3000

    icon.source: iconSource
    // Size the icon from the button's height rather than its background.
    // Material's background spans the full button width when the content
    // isn't square, so binding the icon to it feeds the button's width back
    // into its own implicit width and the toolbar layout grows without bound.
    icon.width: height / 2
    icon.height: height / 2

    Layout.preferredHeight: implicitHeight

    background: Rectangle {
        radius: 11
        color: button.down ? Velvet.wine : button.emphasized ?
                   (button.hovered ? "#B2384A" : Velvet.primary) :
                   (button.hovered ? Velvet.hover : Velvet.raised)
        border.color: button.visualFocus ? Velvet.focus : Velvet.outline
        border.width: button.visualFocus ? 2 : 1
        opacity: button.enabled ? 1 : 0.45

        Behavior on color { ColorAnimation { duration: 100 } }
    }

    Keys.onReturnPressed: {
        clicked()
    }

    Keys.onEnterPressed: {
        clicked()
    }

    Keys.onRightPressed: {
        nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocus)
    }

    Keys.onLeftPressed: {
        nextItemInFocusChain(false).forceActiveFocus(Qt.TabFocus)
    }
}
