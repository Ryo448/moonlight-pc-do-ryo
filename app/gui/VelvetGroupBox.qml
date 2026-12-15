import QtQuick 2.9
import QtQuick.Controls 2.2
import "Velvet.js" as Velvet

GroupBox {
    id: group
    padding: 18

    label: Label {
        x: group.leftPadding
        y: 14
        width: group.availableWidth
        text: group.title
        color: Velvet.focus
        elide: Text.ElideRight
        font.pixelSize: 18
        font.weight: Font.DemiBold
    }

    topPadding: label.implicitHeight + 26

    background: Rectangle {
        radius: 16
        color: Velvet.surface
        border.color: Velvet.outline
    }
}
