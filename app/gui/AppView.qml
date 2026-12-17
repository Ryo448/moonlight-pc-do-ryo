import QtQuick 2.9
import QtQuick.Controls 2.2
import "Velvet.js" as Velvet

import AppModel 1.0
import ComputerManager 1.0
import SdlGamepadKeyNavigation 1.0

CenteredGridView {
    property int computerIndex
    property AppModel appModel : createModel()
    property bool activated
    property bool showHiddenGames
    property bool showGames
    readonly property bool canWatchRunningApp: appModel.runningAppId !== 0

    id: appGrid
    focus: true
    activeFocusOnTab: true
    clip: true
    minMargin: window.width >= 780 ? 28 : 12
    topMargin: 18
    bottomMargin: 18
    cellWidth: 196
    cellHeight: 286

    function computerLost()
    {
        // Go back to the PC view on PC loss
        stackView.pop()
    }

    Component.onCompleted: {
        // Don't show any highlighted item until interacting with them.
        // We do this here instead of onActivated to avoid losing the user's
        // selection when backing out of a different page of the app.
        currentIndex = -1
    }

    StackView.onActivated: {
        appModel.computerLost.connect(computerLost)
        activated = true

        // Highlight the first item if a gamepad is connected
        if (currentIndex === -1 && SdlGamepadKeyNavigation.getConnectedGamepads() > 0) {
            currentIndex = 0
        }

        if (!showGames && !showHiddenGames) {
            // Check if there's a direct launch app
            var directLaunchAppIndex = model.getDirectLaunchAppIndex();
            if (directLaunchAppIndex >= 0) {
                // Start the direct launch app if nothing else is running
                currentIndex = directLaunchAppIndex
                currentItem.launchOrResumeSelectedApp(false)

                // Set showGames so we will not loop when the stream ends
                showGames = true
            }
        }
    }

    StackView.onDeactivating: {
        appModel.computerLost.disconnect(computerLost)
        activated = false
    }

    function createModel()
    {
        var model = Qt.createQmlObject('import AppModel 1.0; AppModel {}', parent, '')
        model.initialize(ComputerManager, computerIndex, showHiddenGames)
        return model
    }

    model: appModel

    function confirmSpectator() {
        spectatorDialog.appId = appModel.runningAppId
        spectatorDialog.appName = appModel.getRunningAppName()
        spectatorDialog.open()
    }

    delegate: NavigableItemDelegate {
        id: appCard
        width: appGrid.cellWidth - 12
        height: appGrid.cellHeight - 12
        grid: appGrid
        hoverEnabled: true

        property alias appContextMenu: appContextMenuLoader.item

        Accessible.name: model.name
        Accessible.description: model.running ? qsTr("Running") : model.hidden ? qsTr("Hidden") : ""

        background: Rectangle {
            radius: 16
            color: appCard.down ? Velvet.wine : appCard.hovered ? Velvet.raised : Velvet.surface
            border.color: appCard.highlighted || appCard.visualFocus ? Velvet.focus : Velvet.outline
            border.width: appCard.highlighted || appCard.visualFocus ? 2 : 1
        }

        Rectangle {
            id: poster
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: appTitle.top
            anchors.margins: 8
            color: Velvet.raised
            radius: 10
            clip: true

            Image {
                id: appIcon
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                source: model.boxart
                visible: status === Image.Ready && !isPlaceholder

                // Official NVIDIA art may share dimensions with a placeholder.
                readonly property bool isPlaceholder: !model.isAppCollectorGame &&
                    ((sourceSize.width === 130 && sourceSize.height === 180) ||
                     (sourceSize.width === 628 && sourceSize.height === 888) ||
                     (sourceSize.width === 200 && sourceSize.height === 266))
            }

            Image {
                anchors.centerIn: parent
                width: 76
                height: 76
                source: "qrc:/res/velvet-moon.png"
                sourceSize.width: 152
                sourceSize.height: 152
                fillMode: Image.PreserveAspectFit
                visible: !appIcon.visible
            }

            NavigableToolButton {
                id: appOptions
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 5
                width: 36
                height: 36
                focusPolicy: Qt.NoFocus
                iconSource: "qrc:/res/velvet-more.svg"
                Accessible.name: qsTr("More options")
                ToolTip.text: Accessible.name
                ToolTip.visible: hovered && !appContextMenu.visible
                onClicked: appContextMenu.open()
            }

            Label {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.margins: 7
                visible: model.running || model.hidden
                text: model.running ? qsTr("Running") : qsTr("Hidden")
                color: model.running ? Velvet.onWine : Velvet.text
                font.pixelSize: 12
                font.weight: Font.DemiBold
                padding: 6

                background: Rectangle {
                    radius: 7
                    color: model.running ? Velvet.wine : Velvet.surface
                    border.color: model.running ? "#6B3946" : Velvet.outline
                }
            }
        }

        Label {
            id: appTitle
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            anchors.bottomMargin: 12
            text: model.name
            elide: Text.ElideRight
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }

        ToolTip.text: model.name
        ToolTip.delay: 800
        ToolTip.visible: (hovered || highlighted) && appTitle.truncated

        onContextMenuRequested: appContextMenu.open()

        function launchOrResumeSelectedApp(quitExistingApp)
        {
            var runningId = appModel.getRunningAppId()
            if (runningId !== 0 && runningId !== model.appid) {
                if (quitExistingApp) {
                    quitAppDialog.appName = appModel.getRunningAppName()
                    quitAppDialog.segueToStream = true
                    quitAppDialog.nextAppName = model.name
                    quitAppDialog.nextAppIndex = index
                    quitAppDialog.open()
                }

                return
            }

            var component = Qt.createComponent("StreamSegue.qml")
            var segue = component.createObject(stackView, {
                                                   "appName": model.name,
                                                   "session": appModel.createSessionForApp(index),
                                                   "isResume": runningId === model.appid
                                               })
            stackView.push(segue)
        }

        onClicked: {
            launchOrResumeSelectedApp(true)
        }

        onPressAndHold: {
            // popup() ensures the menu appears under the mouse cursor
            if (appContextMenu.popup) {
                appContextMenu.popup()
            }
            else {
                // Qt 5.9 doesn't have popup()
                appContextMenu.open()
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton;
            onClicked: {
                parent.pressAndHold()
            }
        }

        Keys.onReturnPressed: {
            // Open the app context menu if activated via the gamepad or keyboard
            // for running games. If the game isn't running, the above onClicked
            // method will handle the launch.
            if (model.running) {
                // This will be keyboard/gamepad driven so use
                // open() instead of popup()
                appContextMenu.open()
            }
        }

        Keys.onEnterPressed: {
            // Open the app context menu if activated via the gamepad or keyboard
            // for running games. If the game isn't running, the above onClicked
            // method will handle the launch.
            if (model.running) {
                // This will be keyboard/gamepad driven so use
                // open() instead of popup()
                appContextMenu.open()
            }
        }

        Keys.onMenuPressed: {
            // This will be keyboard/gamepad driven so use open() instead of popup()
            appContextMenu.open()
        }

        function doQuitGame() {
            quitAppDialog.appName = appModel.getRunningAppName()
            quitAppDialog.segueToStream = false
            quitAppDialog.open()
        }

        Loader {
            id: appContextMenuLoader
            sourceComponent: NavigableMenu {
                id: appContextMenu
                initiator: appCard
                x: Math.max(0, appCard.width - width)
                y: 49
                NavigableMenuItem {
                    text: model.running ? qsTr("Resume Game") : qsTr("Launch Game")
                    onTriggered: launchOrResumeSelectedApp(true)
                }
                NavigableMenuItem {
                    text: qsTr("Quit Game")
                    onTriggered: doQuitGame()
                    visible: model.running
                }
                NavigableMenuItem {
                    checkable: true
                    checked: model.directLaunch
                    text: qsTr("Direct Launch")
                    onTriggered: appModel.setAppDirectLaunch(model.index, !model.directLaunch)
                    enabled: !model.hidden

                    ToolTip.text: qsTr("Launch this app immediately when the host is selected, bypassing the app selection grid.")
                    ToolTip.delay: 1000
                    ToolTip.timeout: 3000
                    ToolTip.visible: hovered
                }
                NavigableMenuItem {
                    checkable: true
                    checked: model.hidden
                    text: qsTr("Hide Game")
                    onTriggered: appModel.setAppHidden(model.index, !model.hidden)
                    enabled: model.hidden || (!model.running && !model.directLaunch)

                    ToolTip.text: qsTr("Hide this game from the app grid. To access hidden games, right-click on the host and choose %1.").arg(qsTr("View All Apps"))
                    ToolTip.delay: 1000
                    ToolTip.timeout: 5000
                    ToolTip.visible: hovered
                }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        width: Math.min(parent.width - 40, 430)
        spacing: 10
        visible: appGrid.count === 0

        Label {
            width: parent.width
            text: qsTr("No apps to display")
            font.pixelSize: 28
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }

        Label {
            width: parent.width
            text: qsTr("This computer doesn't seem to have any applications or some applications are hidden")
            color: Velvet.muted
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }
    }

    NavigableMessageDialog {
        id: spectatorDialog
        property int appId
        property string appName
        text: qsTr("Watch the running app with controls disabled? Press Ctrl+Alt+Enter to enable controls during the stream.")
        standardButtons: Dialog.Yes | Dialog.No
        onAccepted: {
            var session = appModel.createSpectatorSession(appId)
            if (session) {
                stackView.push("qrc:/gui/StreamSegue.qml", {"session": session, "appName": appName, "isResume": true})
            } else {
                spectatorUnavailableDialog.open()
            }
        }
    }

    NavigableMessageDialog {
        id: spectatorUnavailableDialog
        text: qsTr("The app you chose to watch is no longer available.")
        standardButtons: Dialog.Ok
    }

    NavigableMessageDialog {
        id: quitAppDialog
        property string appName : ""
        property bool segueToStream : false
        property string nextAppName: ""
        property int nextAppIndex: 0
        text:qsTr("Are you sure you want to quit %1? Any unsaved progress will be lost.").arg(appName)
        standardButtons: Dialog.Yes | Dialog.No

        function quitApp() {
            var component = Qt.createComponent("QuitSegue.qml")
            var params = {"appName": appName, "quitRunningAppFn": function() { appModel.quitRunningApp() }}
            if (segueToStream) {
                // Store the session and app name if we're going to stream after
                // successfully quitting the old app.
                params.nextAppName = nextAppName
                params.nextSession = appModel.createSessionForApp(nextAppIndex)
            }
            else {
                params.nextAppName = null
                params.nextSession = null
            }

            stackView.push(component.createObject(stackView, params))
        }

        onAccepted: quitApp()
    }

    ScrollBar.vertical: ScrollBar {}
}
