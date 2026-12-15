import QtQuick 2.9
import QtQuick.Controls 2.2
import QtQuick.Layouts 1.3
import "Velvet.js" as Velvet

import ComputerModel 1.0

import ComputerManager 1.0
import StreamingPreferences 1.0
import SystemProperties 1.0
import SdlGamepadKeyNavigation 1.0

CenteredGridView {
    property ComputerModel computerModel : createModel()

    id: pcGrid
    focus: true
    activeFocusOnTab: true
    clip: true
    minMargin: window.width >= 780 ? 28 : 12
    topMargin: 18
    bottomMargin: 18
    readonly property int columns: Math.max(1, Math.min(4, Math.floor(availableWidth / 320)))
    cellWidth: Math.max(1, Math.min(400, availableWidth / columns))
    horizontalMargin: minMargin
    cellHeight: 128
    objectName: qsTr("Computers")

    Component.onCompleted: {
        // Don't show any highlighted item until interacting with them.
        // We do this here instead of onActivated to avoid losing the user's
        // selection when backing out of a different page of the app.
        currentIndex = -1
    }

    // Note: Any initialization done here that is critical for streaming must
    // also be done in CliStartStreamSegue.qml, since this code does not run
    // for command-line initiated streams.
    StackView.onActivated: {
        // Setup signals on CM
        ComputerManager.computerAddCompleted.connect(addComplete)

        // Highlight the first item if a gamepad is connected
        if (currentIndex === -1 && SdlGamepadKeyNavigation.getConnectedGamepads() > 0) {
            currentIndex = 0
        }
    }

    StackView.onDeactivating: {
        ComputerManager.computerAddCompleted.disconnect(addComplete)
    }

    function pairingComplete(error)
    {
        // Close the PIN dialog
        pairDialog.close()

        // Display a failed dialog if we got an error
        if (error !== undefined) {
            errorDialog.text = error
            errorDialog.helpText = ""
            errorDialog.open()
        }
    }

    function addComplete(success, detectedPortBlocking)
    {
        if (!success) {
            errorDialog.text = qsTr("Unable to connect to the specified PC.")

            if (detectedPortBlocking) {
                errorDialog.text += "\n\n" + qsTr("This PC's Internet connection is blocking Moonlight. Streaming over the Internet may not work while connected to this network.")
            }
            else {
                errorDialog.helpText = qsTr("Click the Help button for possible solutions.")
            }

            errorDialog.open()
        }
    }

    function createModel()
    {
        var model = Qt.createQmlObject('import ComputerModel 1.0; ComputerModel {}', parent, '')
        model.initialize(ComputerManager)
        model.pairingCompleted.connect(pairingComplete)
        model.connectionTestCompleted.connect(testConnectionDialog.connectionTestComplete)
        return model
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - 40, 480)
        spacing: 10
        visible: pcGrid.count === 0

        Image {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: pcGrid.height >= 360 ? 138 : 80
            Layout.preferredHeight: width
            source: "qrc:/res/velvet-moon.png"
            sourceSize.width: 300
            sourceSize.height: 300
            fillMode: Image.PreserveAspectFit
            mipmap: true
        }

        Label {
            Layout.fillWidth: true
            text: qsTr("Connect to a PC")
            font.pixelSize: 32
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }

        Label {
            Layout.fillWidth: true
            text: StreamingPreferences.enableMdns ?
                      qsTr("Searching for compatible hosts on your local network...") :
                      qsTr("Automatic PC discovery is disabled. Add your PC manually.")
            color: Velvet.muted
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }

        BusyIndicator {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 23
            Layout.preferredHeight: 23
            visible: StreamingPreferences.enableMdns
            running: visible
        }

        NavigableToolButton {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 6
            Layout.preferredWidth: Math.max(132, contentItem.implicitWidth + 24)
            emphasized: true
            text: qsTr("Add PC")
            iconSource: "qrc:/res/ic_add_to_queue_white_48px.svg"
            display: AbstractButton.TextBesideIcon
            onClicked: window.openAddPc()
        }
    }

    model: computerModel

    delegate: NavigableItemDelegate {
        id: hostCard
        width: pcGrid.cellWidth - 12
        height: pcGrid.cellHeight - 12
        grid: pcGrid
        hoverEnabled: true

        property alias pcContextMenu: pcContextMenuLoader.item
        readonly property bool needsPairing: !model.statusUnknown && model.online && !model.paired
        readonly property bool ready: !model.statusUnknown && model.online && model.paired
        readonly property string statusText: model.statusUnknown ? qsTr("Checking…") :
                                                 needsPairing ? qsTr("Unpaired") :
                                                 ready ? qsTr("Online") : qsTr("Offline")

        Accessible.name: model.name
        Accessible.description: statusText

        background: Rectangle {
            radius: 16
            color: hostCard.down ? Velvet.wine : hostCard.hovered ? Velvet.raised : Velvet.surface
            border.color: hostCard.highlighted || hostCard.visualFocus ? Velvet.focus :
                          hostCard.ready ? "#6B3946" : Velvet.outline
            border.width: hostCard.highlighted || hostCard.visualFocus ? 2 : 1
        }

        Rectangle {
            id: hostTile
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            width: 54
            height: 54
            radius: 14
            color: hostCard.needsPairing ? Velvet.amberSurface : hostCard.ready ? Velvet.wine : Velvet.raised

            Image {
                anchors.centerIn: parent
                width: 26
                height: 26
                visible: !model.statusUnknown
                source: hostCard.needsPairing ? "qrc:/res/baseline-lock-24px.svg" :
                            "qrc:/res/desktop_windows-48px.svg"
            }

            BusyIndicator {
                anchors.centerIn: parent
                width: 26
                height: 26
                visible: model.statusUnknown
                running: visible
            }
        }

        Column {
            anchors.left: hostTile.right
            anchors.right: hostOptions.left
            anchors.leftMargin: 14
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 7

            Label {
                id: pcNameText
                width: parent.width
                text: model.name
                font.pixelSize: 19
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Label {
                width: parent.width
                text: hostCard.statusText
                color: hostCard.needsPairing ? Velvet.amber : hostCard.ready ? Velvet.focus : Velvet.muted
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }

        NavigableToolButton {
            id: hostOptions
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 38
            height: 38
            focusPolicy: Qt.NoFocus
            iconSource: "qrc:/res/velvet-more.svg"
            Accessible.name: qsTr("More options")
            ToolTip.text: Accessible.name
            ToolTip.visible: hovered && !pcContextMenu.visible
            onClicked: pcContextMenu.open()
        }

        ToolTip.text: model.name
        ToolTip.delay: 800
        ToolTip.visible: (hovered || highlighted) && pcNameText.truncated

        onContextMenuRequested: pcContextMenu.open()

        Loader {
            id: pcContextMenuLoader
            sourceComponent: NavigableMenu {
                id: pcContextMenu
                initiator: hostCard
                x: hostOptions.x + hostOptions.width - width
                y: hostOptions.y + hostOptions.height + 4
                MenuItem {
                    text: qsTr("PC Status: %1").arg(hostCard.statusText)
                    font.bold: true
                    enabled: false
                }
                NavigableMenuItem {
                    text: qsTr("View All Apps")
                    onTriggered: {
                        var component = Qt.createComponent("AppView.qml")
                        var appView = component.createObject(stackView, {"computerIndex": index, "objectName": model.name, "showHiddenGames": true})
                        stackView.push(appView)
                    }
                    visible: model.online && model.paired
                }
                NavigableMenuItem {
                    text: qsTr("Wake PC")
                    onTriggered: computerModel.wakeComputer(index)
                    visible: !model.online && model.wakeable
                }
                NavigableMenuItem {
                    text: qsTr("Test Network")
                    onTriggered: {
                        computerModel.testConnectionForComputer(index)
                        testConnectionDialog.open()
                    }
                }

                NavigableMenuItem {
                    text: qsTr("Rename PC")
                    onTriggered: {
                        renamePcDialog.pcIndex = index
                        renamePcDialog.originalName = model.name
                        renamePcDialog.open()
                    }
                }
                NavigableMenuItem {
                    text: qsTr("Delete PC")
                    onTriggered: {
                        deletePcDialog.pcIndex = index
                        deletePcDialog.pcName = model.name
                        deletePcDialog.open()
                    }
                }
                NavigableMenuItem {
                    text: qsTr("View Details")
                    onTriggered: {
                        showPcDetailsDialog.pcDetails = model.details
                        showPcDetailsDialog.open()
                    }
                }
            }
        }

        onClicked: {
            if (model.online) {
                if (!model.serverSupported) {
                    errorDialog.text = qsTr("The version of GeForce Experience on %1 is not supported by this build of Moonlight. You must update Moonlight to stream from %1.").arg(model.name)
                    errorDialog.helpText = ""
                    errorDialog.open()
                }
                else if (model.paired) {
                    // go to game view
                    var component = Qt.createComponent("AppView.qml")
                    var appView = component.createObject(stackView, {"computerIndex": index, "objectName": model.name})
                    stackView.push(appView)
                }
                else {
                    var pin = computerModel.generatePinString()

                    // Kick off pairing in the background
                    computerModel.pairComputer(index, pin)

                    // Display the pairing dialog
                    pairDialog.pin = pin
                    pairDialog.open()
                }
            } else if (!model.online) {
                // Using open() here because it may be activated by keyboard
                pcContextMenu.open()
            }
        }

        onPressAndHold: {
            // popup() ensures the menu appears under the mouse cursor
            if (pcContextMenu.popup) {
                pcContextMenu.popup()
            }
            else {
                // Qt 5.9 doesn't have popup()
                pcContextMenu.open()
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton;
            onClicked: {
                parent.pressAndHold()
            }
        }

        Keys.onMenuPressed: {
            // We must use open() here so the menu is positioned on
            // the ItemDelegate and not where the mouse cursor is
            pcContextMenu.open()
        }

        Keys.onDeletePressed: {
            deletePcDialog.pcIndex = index
            deletePcDialog.pcName = model.name
            deletePcDialog.open()
        }
    }

    ErrorMessageDialog {
        id: errorDialog

        // Using Setup-Guide here instead of Troubleshooting because it's likely that users
        // will arrive here by forgetting to enable GameStream or not forwarding ports.
        helpUrl: "https://github.com/moonlight-stream/moonlight-docs/wiki/Setup-Guide"
    }

    NavigableMessageDialog {
        id: pairDialog
        closePolicy: Popup.CloseOnEscape

        // don't allow edits to the rest of the window while open
        property string pin : "0000"
        text:qsTr("Please enter %1 on your host PC. This dialog will close when pairing is completed.").arg(pin)+"\n\n"+
             qsTr("If your host PC is running Sunshine, navigate to the Sunshine web UI to enter the PIN.")
        standardButtons: Dialog.Cancel
        onRejected: {
            // FIXME: We should interrupt pairing here
        }
    }

    NavigableMessageDialog {
        id: deletePcDialog
        // don't allow edits to the rest of the window while open
        property int pcIndex : -1
        property string pcName : ""
        text: qsTr("Are you sure you want to remove '%1'?").arg(pcName)
        standardButtons: Dialog.Yes | Dialog.No

        onAccepted: {
            computerModel.deleteComputer(pcIndex)
        }
    }

    NavigableMessageDialog {
        id: testConnectionDialog
        closePolicy: Popup.CloseOnEscape
        standardButtons: Dialog.Ok

        onAboutToShow: {
            testConnectionDialog.text = qsTr("Moonlight is testing your network connection to determine if any required ports are blocked.") + "\n\n" + qsTr("This may take a few seconds…")
            showSpinner = true
        }

        function connectionTestComplete(result, blockedPorts)
        {
            if (result === -1) {
                text = qsTr("The network test could not be performed because none of Moonlight's connection testing servers were reachable from this PC. Check your Internet connection or try again later.")
                imageSrc = "qrc:/res/baseline-warning-24px.svg"
            }
            else if (result === 0) {
                text = qsTr("This network does not appear to be blocking Moonlight. If you still have trouble connecting, check your PC's firewall settings.") + "\n\n" + qsTr("If you are trying to stream over the Internet, install the Moonlight Internet Hosting Tool on your gaming PC and run the included Internet Streaming Tester to check your gaming PC's Internet connection.")
                imageSrc = "qrc:/res/baseline-check_circle_outline-24px.svg"
            }
            else {
                text = qsTr("Your PC's current network connection seems to be blocking Moonlight. Streaming over the Internet may not work while connected to this network.") + "\n\n" + qsTr("The following network ports were blocked:") + "\n"
                text += blockedPorts
                imageSrc = "qrc:/res/baseline-error_outline-24px.svg"
            }

            // Stop showing the spinner and show the image instead
            showSpinner = false
        }
    }

    NavigableDialog {
        id: renamePcDialog
        property string label: qsTr("Enter the new name for this PC:")
        property string originalName
        property int pcIndex : -1;

        standardButtons: Dialog.Ok | Dialog.Cancel

        onOpened: {
            // Force keyboard focus on the textbox so keyboard navigation works
            editText.forceActiveFocus()
        }

        onClosed: {
            editText.clear()
        }

        onAccepted: {
            if (editText.text) {
                computerModel.renameComputer(pcIndex, editText.text)
            }
        }

        ColumnLayout {
            Label {
                text: renamePcDialog.label
                font.bold: true
            }

            TextField {
                id: editText
                placeholderText: renamePcDialog.originalName
                Layout.fillWidth: true
                focus: true

                Keys.onReturnPressed: {
                    renamePcDialog.accept()
                }

                Keys.onEnterPressed: {
                    renamePcDialog.accept()
                }
            }
        }
    }

    NavigableMessageDialog {
        id: showPcDetailsDialog
        property string pcDetails : "";
        text: showPcDetailsDialog.pcDetails
        imageSrc: "qrc:/res/baseline-help_outline-24px.svg"
        standardButtons: Dialog.Ok
    }

    ScrollBar.vertical: ScrollBar {}
}
