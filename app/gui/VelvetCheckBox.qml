import QtQuick 2.9
import QtQuick.Controls 2.2
import "Velvet.js" as Velvet

CheckBox {
    id: checkBox

    contentItem: Label {
        text: checkBox.text
        font: checkBox.font
        color: Velvet.text
        opacity: checkBox.enabled ? 1 : 0.42
        leftPadding: checkBox.mirrored ? 0 : checkBox.indicator.width + checkBox.spacing
        rightPadding: checkBox.mirrored ? checkBox.indicator.width + checkBox.spacing : 0
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
    }
}
