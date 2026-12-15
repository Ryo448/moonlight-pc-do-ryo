import QtQuick 2.9
import QtQuick.Controls 2.2

GridView {
    property int minMargin: 10
    property real availableWidth: Math.max(0, width - 2 * minMargin)
    property int itemsPerRow: Math.floor(availableWidth / cellWidth)
    property real horizontalMargin: itemsPerRow < count && availableWidth >= cellWidth ?
                                        minMargin + (availableWidth % cellWidth) / 2 : minMargin

    leftMargin: horizontalMargin
    rightMargin: horizontalMargin

    boundsBehavior: Flickable.OvershootBounds
}
