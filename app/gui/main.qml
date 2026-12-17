import QtQuick 2.9
import QtQuick.Controls 2.2
import QtQuick.Layouts 1.3
import QtQuick.Window 2.2
import QtQml.Models 2.2
import QtQuick.Controls.Material 2.2
import "Velvet.js" as Velvet

import ComputerManager 1.0
import AutoUpdateChecker 1.0
import StreamingPreferences 1.0
import SystemProperties 1.0
import SdlGamepadKeyNavigation 1.0

ApplicationWindow {
    property bool pollingActive: false

    // Set by SettingsView to force the back operation to pop all
    // pages except the initial view. This is required when doing
    // a retranslate() because AppView breaks for some reason.
    property bool clearOnBack: false

    id: window
    width: 1180
    height: 720
    title: "Moonlight Velvet"
    color: Velvet.canvas

    readonly property bool onComputers: stackView.currentItem instanceof PcView
    readonly property bool onLibrary: stackView.currentItem instanceof AppView
    readonly property bool onSettings: stackView.currentItem instanceof SettingsView

    Material.background: Velvet.surface
    Material.foreground: Velvet.text

    function openAddPc() {
        if (onComputers) {
            addPcDialog.open()
        }
    }

    // This function runs prior to creation of the initial StackView item
    function doEarlyInit() {
        SdlGamepadKeyNavigation.enable()
    }

    Component.onCompleted: {
        // Show the window according to the user's preferences
        if (SystemProperties.hasDesktopEnvironment) {
            if (StreamingPreferences.uiDisplayMode == StreamingPreferences.UI_MAXIMIZED) {
                window.showMaximized()
            }
            else if (StreamingPreferences.uiDisplayMode == StreamingPreferences.UI_FULLSCREEN) {
                window.showFullScreen()
            }
            else {
                window.show()
            }
        } else {
            window.showFullScreen()
        }

        if (isGuiLaunch) {
            // Display any modal dialogs for configuration warnings
            if (StreamingPreferences.configurationWarnings) {
                if (SystemProperties.isWow64) {
                    wow64Dialog.open()
                }

                // Hardware acceleration and unmapped gamepads are checked asynchronously
                SystemProperties.hasHardwareAccelerationChanged.connect(hasHardwareAccelerationChanged)
                SystemProperties.unmappedGamepadsChanged.connect(hasUnmappedGamepadsChanged)
            }

            // We still need to load the remaining properties even if config warnings are disabled,
            // since some of them are used by the SettingsView to enable/disable certain options.
            SystemProperties.startAsyncLoad()
        }
    }

    function hasHardwareAccelerationChanged() {
        if (!SystemProperties.hasHardwareAcceleration && StreamingPreferences.videoDecoderSelection !== StreamingPreferences.VDS_FORCE_SOFTWARE) {
            noHwDecoderDialog.open()
        }
    }

    function hasUnmappedGamepadsChanged() {
        if (SystemProperties.unmappedGamepads) {
            unmappedGamepadDialog.unmappedGamepads = SystemProperties.unmappedGamepads
            unmappedGamepadDialog.open()
        }
    }

    // It would be better to use TextMetrics here, but it always lays out
    // the text slightly more compactly than real Text does in ToolTip,
    // causing unexpected line breaks to be inserted
    Text {
        id: tooltipTextLayoutHelper
        visible: false
        font: ToolTip.toolTip.font
        text: ToolTip.toolTip.text
    }

    // This configures the maximum width of the singleton attached QML ToolTip. If left unconstrained,
    // it will never insert a line break and just extend on forever.
    ToolTip.toolTip.contentWidth: Math.min(tooltipTextLayoutHelper.width, 400)
    ToolTip.toolTip.exit: Transition {}

    function goBack() {
        if (clearOnBack) {
            // Pop all items except the first one
            stackView.pop(null)
            clearOnBack = false
        }
        else {
            stackView.pop()
        }
    }

    StackView {
        id: stackView
        anchors.fill: parent
        focus: true

        pushEnter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 140; easing.type: Easing.OutCubic }
        }
        popEnter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 140; easing.type: Easing.OutCubic }
        }
        pushExit: Transition {}
        popExit: Transition {}

        Component.onCompleted: {
            // Perform our early initialization before constructing
            // the initial view and pushing it to the StackView
            doEarlyInit()
            push(initialView)
        }

        onCurrentItemChanged: {
            // Ensure focus travels to the next view when going back
            if (currentItem) {
                currentItem.forceActiveFocus()
            }
        }

        Keys.onEscapePressed: {
            if (depth > 1) {
                goBack()
            }
            else {
                quitConfirmationDialog.open()
            }
        }

        Keys.onBackPressed: {
            if (depth > 1) {
                goBack()
            }
            else {
                quitConfirmationDialog.open()
            }
        }

        Keys.onMenuPressed: {
            settingsButton.clicked()
        }

        // This is a keypress we've reserved for letting the
        // SdlGamepadKeyNavigation object tell us to show settings
        // when Menu is consumed by a focused control.
        Keys.onHangupPressed: {
            settingsButton.clicked()
        }
    }

    // This timer keeps us polling for 5 minutes of inactivity
    // to allow the user to work with Moonlight on a second display
    // while dealing with configuration issues. This will ensure
    // machines come online even if the input focus isn't on Moonlight.
    Timer {
        id: inactivityTimer
        interval: 5 * 60000
        onTriggered: {
            if (!active && pollingActive) {
                ComputerManager.stopPollingAsync()
                pollingActive = false
            }
        }
    }

    onVisibleChanged: {
        // Polling is only managed from the window for a normal GUI launch;
        // CLI commands (stream/quit/pair) manage it via the ComputerSeeker.
        if (isGuiLaunch) {
            // When we become invisible while streaming is going on,
            // stop polling immediately.
            if (!visible) {
                inactivityTimer.stop()

                if (pollingActive) {
                    ComputerManager.stopPollingAsync()
                    pollingActive = false
                }
            }
            else if (active) {
                // When we become visible and active again, start polling
                inactivityTimer.stop()

                // Restart polling if it was stopped
                if (!pollingActive) {
                    ComputerManager.startPolling()
                    pollingActive = true
                }
            }
        }

        // Poll for gamepad input only when the window is in focus
        SdlGamepadKeyNavigation.notifyWindowFocus(visible && active)
    }

    onActiveChanged: {
        // Polling is only managed from the window for a normal GUI launch;
        // CLI commands (stream/quit/pair) manage it via the ComputerSeeker.
        if (isGuiLaunch) {
            if (active) {
                // Stop the inactivity timer
                inactivityTimer.stop()

                // Restart polling if it was stopped
                if (!pollingActive) {
                    ComputerManager.startPolling()
                    pollingActive = true
                }
            }
            else {
                // Start the inactivity timer to stop polling
                // if focus does not return within a few minutes.
                inactivityTimer.restart()
            }
        }

        // Poll for gamepad input only when the window is in focus
        SdlGamepadKeyNavigation.notifyWindowFocus(visible && active)
    }

    function navigateTo(url, objectType)
    {
        var existingItem = stackView.find(function(item, index) {
            return item instanceof objectType
        })

        if (existingItem !== null) {
            // Pop to the existing item
            stackView.pop(existingItem)
        }
        else {
            // Create a new item
            stackView.push(url)
        }
    }

    header: Column {
        width: window.width

        ToolBar {
            id: toolBar
            width: parent.width
            height: 68

            background: Rectangle {
                color: Velvet.surface
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: Velvet.outline
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: window.width >= 780 ? 28 : 12
                anchors.rightMargin: anchors.leftMargin
                spacing: 8

                NavigableToolButton {
                    visible: stackView.depth > 1
                    iconSource: "qrc:/res/arrow_left.svg"
                    Accessible.name: qsTr("Back")
                    ToolTip.text: Accessible.name
                    ToolTip.visible: hovered && !categoryMenu.visible && !moreMenu.visible
                    onClicked: goBack()
                    Keys.onDownPressed: stackView.currentItem.forceActiveFocus(Qt.TabFocus)
                }

                Image {
                    Layout.preferredWidth: 36
                    Layout.preferredHeight: 36
                    visible: window.width >= 520 || stackView.depth <= 1
                    source: "qrc:/res/velvet-moon.png"
                    sourceSize.width: 72
                    sourceSize.height: 72
                    fillMode: Image.PreserveAspectFit
                    mipmap: true
                }

                Label {
                    text: "Moonlight Velvet"
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    Layout.fillWidth: !sectionTitle.visible
                }

                Label {
                    id: sectionTitle
                    visible: window.width >= 580 || !window.onComputers
                    Layout.fillWidth: visible
                    Layout.leftMargin: window.width >= 580 ? 14 : 4
                    text: stackView.currentItem ? stackView.currentItem.objectName : ""
                    color: Velvet.muted
                    font.pixelSize: 14
                    elide: Text.ElideRight
                }

                NavigableToolButton {
                    visible: window.onComputers && stackView.currentItem.count > 0
                    emphasized: true
                    iconSource: "qrc:/res/ic_add_to_queue_white_48px.svg"
                    text: window.width >= 700 ? qsTr("Add PC") : ""
                    display: text ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                    Layout.preferredWidth: text ? Math.max(104, contentItem.implicitWidth + 24) : 42
                    Accessible.name: qsTr("Add PC manually")
                    ToolTip.text: Accessible.name
                    ToolTip.visible: hovered && !categoryMenu.visible && !moreMenu.visible
                    onClicked: window.openAddPc()
                    Keys.onDownPressed: stackView.currentItem.forceActiveFocus(Qt.TabFocus)
                }

                NavigableToolButton {
                    id: categoryButton
                    visible: window.onSettings
                    iconSource: "qrc:/res/velvet-list.svg"
                    text: window.width >= 780 ? qsTr("Jump to category") : ""
                    Accessible.name: qsTr("Jump to category")
                    display: text ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                    Layout.preferredWidth: text ? contentItem.implicitWidth + 24 : 42
                    ToolTip.text: Accessible.name
                    ToolTip.visible: hovered && !categoryMenu.visible && !moreMenu.visible
                    onClicked: categoryMenu.open()
                    Keys.onDownPressed: stackView.currentItem.forceActiveFocus(Qt.TabFocus)

                    NavigableMenu {
                        id: categoryMenu
                        initiator: categoryButton
                        width: 308
                        x: categoryButton.width - width
                        y: categoryButton.height + 6

                        Instantiator {
                            model: window.onSettings ? stackView.currentItem.categoryTitles : []
                            delegate: NavigableMenuItem {
                                text: modelData
                                onTriggered: Qt.callLater(stackView.currentItem.jumpTo, index)
                            }
                            onObjectAdded: categoryMenu.insertItem(index, object)
                            onObjectRemoved: categoryMenu.removeItem(object)
                        }
                    }
                }

                NavigableToolButton {
                    visible: window.onLibrary && stackView.currentItem.canWatchRunningApp
                    iconSource: "qrc:/res/velvet-spectator.svg"
                    Accessible.name: qsTr("Spectator mode")
                    ToolTip.text: Accessible.name
                    ToolTip.visible: hovered
                    onClicked: stackView.currentItem.confirmSpectator()
                    Keys.onDownPressed: stackView.currentItem.forceActiveFocus(Qt.TabFocus)
                }

                NavigableToolButton {
                    id: settingsButton
                    iconSource: "qrc:/res/settings.svg"
                    emphasized: window.onSettings
                    Accessible.name: qsTr("Settings")
                    ToolTip.text: Accessible.name
                    ToolTip.visible: hovered && !categoryMenu.visible && !moreMenu.visible
                    onClicked: navigateTo("qrc:/gui/SettingsView.qml", SettingsView)
                    Keys.onDownPressed: stackView.currentItem.forceActiveFocus(Qt.TabFocus)
                }

                NavigableToolButton {
                    id: moreButton
                    visible: SystemProperties.hasBrowser || updateUrl !== ""
                    property string updateUrl: ""
                    property string updateVersion: ""
                    iconSource: "qrc:/res/velvet-more.svg"
                    Accessible.name: qsTr("More options")
                    ToolTip.text: Accessible.name
                    ToolTip.visible: hovered && !categoryMenu.visible && !moreMenu.visible
                    onClicked: moreMenu.open()
                    Keys.onDownPressed: stackView.currentItem.forceActiveFocus(Qt.TabFocus)

                    Rectangle {
                        visible: moreButton.updateUrl !== ""
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: 6
                        width: 7
                        height: 7
                        radius: 4
                        color: Velvet.focus
                    }

                    NavigableMenu {
                        id: moreMenu
                        initiator: moreButton
                        x: moreButton.width - width
                        y: moreButton.height + 6

                        NavigableMenuItem {
                            text: qsTr("Sunshine for Velvet")
                            onTriggered: sunshineGuide.open()
                        }

                        NavigableMenuItem {
                            text: qsTr("Help")
                            visible: SystemProperties.hasBrowser
                            onTriggered: helpShortcut.openGuide()
                        }

                        NavigableMenuItem {
                            text: qsTr("Join our community on Discord")
                            visible: SystemProperties.hasBrowser
                            onTriggered: Qt.openUrlExternally("https://moonlight-stream.org/discord")
                        }

                        NavigableMenuItem {
                            text: qsTr("Upstream Moonlight update %1").arg(moreButton.updateVersion)
                            visible: moreButton.updateUrl !== ""
                            enabled: SystemProperties.hasBrowser && visible
                            onTriggered: Qt.openUrlExternally(moreButton.updateUrl)
                        }

                        MenuItem {
                            text: qsTr("Version %1").arg(SystemProperties.versionString)
                            enabled: false
                        }
                    }

                    function updateAvailable(version, url) {
                        updateVersion = version
                        updateUrl = url
                    }

                    Component.onCompleted: {
                        AutoUpdateChecker.onUpdateAvailable.connect(updateAvailable)
                        AutoUpdateChecker.start()
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: visible ? 56 : 0
            visible: (window.onComputers || window.onLibrary || window.onSettings) && window.height >= 450

            Button {
                id: streamingProfileButton
                anchors.fill: parent
                anchors.leftMargin: window.width >= 780 ? 28 : 12
                anchors.rightMargin: anchors.leftMargin
                anchors.topMargin: 12
                leftPadding: 14
                rightPadding: 14
                topPadding: 0
                bottomPadding: 0
                hoverEnabled: true
                activeFocusOnTab: true
                Accessible.name: profileLabel.text
                Accessible.description: profileSummary.text
                onClicked: quickStreamProfile.open()
                Keys.onReturnPressed: quickStreamProfile.open()
                Keys.onEnterPressed: quickStreamProfile.open()
                Keys.onDownPressed: stackView.currentItem.forceActiveFocus(Qt.TabFocusReason)

                background: Rectangle {
                    radius: 12
                    color: streamingProfileButton.down ? Velvet.primary :
                           streamingProfileButton.hovered ? "#5C2530" : Velvet.wine
                    border.color: streamingProfileButton.visualFocus ? Velvet.focus : "transparent"
                    border.width: 2
                    Behavior on color { ColorAnimation { duration: 100 } }
                }

                contentItem: RowLayout {
                    spacing: 10

                    Rectangle {
                        Layout.preferredWidth: 8
                        Layout.preferredHeight: 8
                        radius: 4
                        color: Velvet.focus
                    }

                    Label {
                        id: profileLabel
                        text: qsTr("Streaming profile")
                        color: Velvet.onWine
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Label {
                        id: profileSummary
                        Layout.maximumWidth: Math.floor(streamingProfileButton.availableWidth * 0.67)
                        text: qsTr("%1 × %2  ·  %3 FPS  ·  %4 Mbps")
                              .arg(StreamingPreferences.width)
                              .arg(StreamingPreferences.height)
                              .arg(StreamingPreferences.fps)
                              .arg((StreamingPreferences.bitrateKbps / 1000).toLocaleString(Qt.locale(), "f", 1))
                        color: Velvet.onWine
                        font.family: Qt.platform.os === "windows" ? "Consolas" : "monospace"
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }

                    Image {
                        source: "qrc:/res/settings.svg"
                        Layout.preferredWidth: 17
                        Layout.preferredHeight: 17
                    }
                }
            }
        }
    }

    NavigableDialog {
        id: sunshineGuide
        title: qsTr("Recommended Sunshine host")
        width: Math.min(520, window.width - 24)

        contentItem: ColumnLayout {
            spacing: 12

            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Velvet.text
                text: qsTr("For the best Velvet experience, install the modified Sunshine on the PC you stream from.")
            }
            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Velvet.text
                text: qsTr("Use Sunshine for a standalone setup or Sunshine Duo if you use DuoStream. Both are available for Windows x64.")
            }
            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Velvet.muted
                text: qsTr("Both editions support the local cursor, which moves without waiting for a video frame, and send copied text from the host to this PC. Other hosts continue to use normal mouse input.")
            }
        }

        footer: DialogButtonBox {
            alignment: Qt.AlignRight
            leftPadding: sunshineGuide.leftPadding
            rightPadding: sunshineGuide.rightPadding
            bottomPadding: 16
            spacing: 8
            background: Item {}

            NavigableToolButton {
                id: sunshineClose
                text: qsTr("Close")
                implicitWidth: Math.max(74, implicitContentWidth + 24)
                DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
            }
            NavigableToolButton {
                id: sunshineDownload
                text: qsTr("Download Sunshine")
                implicitWidth: implicitContentWidth + 24
                emphasized: true
                enabled: SystemProperties.hasBrowser
                DialogButtonBox.buttonRole: DialogButtonBox.ActionRole
                onClicked: Qt.openUrlExternally("https://github.com/Ryo448/Sunshine-do-ryo/releases")
                contentItem: Label {
                    text: sunshineDownload.text
                    font: sunshineDownload.font
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: sunshineDownload.enabled ? Velvet.text : Velvet.muted
                }
            }
        }
        onOpened: (sunshineDownload.enabled ? sunshineDownload : sunshineClose).forceActiveFocus(Qt.TabFocusReason)
    }

    QuickStreamProfileDialog {
        id: quickStreamProfile
        settingsPageActive: window.onSettings
        onProfileApplied: {
            if (window.onSettings) {
                stackView.currentItem.refreshStreamingProfile()
            }
        }
        onClosed: {
            if (streamingProfileButton.visible) {
                streamingProfileButton.forceActiveFocus(Qt.TabFocusReason)
            }
        }
    }

    Shortcut {
        sequence: StandardKey.New
        enabled: window.onComputers
        onActivated: window.openAddPc()
    }

    Shortcut {
        id: helpShortcut
        sequence: StandardKey.HelpContents
        enabled: SystemProperties.hasBrowser
        onActivated: openGuide()
        function openGuide() {
            Qt.openUrlExternally("https://github.com/moonlight-stream/moonlight-docs/wiki/Setup-Guide")
        }
    }

    Shortcut {
        sequence: StandardKey.Preferences
        onActivated: settingsButton.clicked()
    }

    ErrorMessageDialog {
        id: noHwDecoderDialog
        text: qsTr("No functioning hardware accelerated video decoder was detected by Moonlight. " +
                   "Your streaming performance may be severely degraded in this configuration.")
        helpText: qsTr("Click the Help button for more information on solving this problem.")
        helpUrl: "https://github.com/moonlight-stream/moonlight-docs/wiki/Fixing-Hardware-Decoding-Problems"
    }

    NavigableMessageDialog {
        id: wow64Dialog
        standardButtons: Dialog.Ok | Dialog.Cancel
        text: qsTr("This version of Moonlight isn't optimized for your PC. Please download the '%1' version of Moonlight for the best streaming performance.").arg(SystemProperties.friendlyNativeArchName)
        onAccepted: {
            Qt.openUrlExternally("https://github.com/moonlight-stream/moonlight-qt/releases");
        }
    }

    ErrorMessageDialog {
        id: unmappedGamepadDialog
        property string unmappedGamepads : ""
        text: qsTr("Moonlight detected gamepads without a mapping:") + "\n" + unmappedGamepads
        helpTextSeparator: "\n\n"
        helpText: qsTr("Click the Help button for information on how to map your gamepads.")
        helpUrl: "https://github.com/moonlight-stream/moonlight-docs/wiki/Gamepad-Mapping"
    }

    // This dialog appears when quitting via keyboard or gamepad button
    NavigableMessageDialog {
        id: quitConfirmationDialog
        standardButtons: Dialog.Yes | Dialog.No
        text: qsTr("Are you sure you want to quit?")
        // For keyboard/gamepad navigation
        onAccepted: Qt.quit()
    }

    // HACK: This belongs in StreamSegue but keeping a dialog around after the parent
    // dies can trigger bugs in Qt 5.12 that cause the app to crash. For now, we will
    // host this dialog in a QML component that is never destroyed.
    //
    // To repro: Start a stream, cut the network connection to trigger the "Connection
    // terminated" dialog, wait until the app grid times out back to the PC grid, then
    // try to dismiss the dialog.
    ErrorMessageDialog {
        id: streamSegueErrorDialog

        property bool quitAfter: false

        onClosed: {
            if (quitAfter) {
                Qt.quit()
            }

            // StreamSegue assumes its dialog will be re-created each time we
            // start streaming, so fake it by wiping out the text each time.
            text = ""
        }
    }

    NavigableDialog {
        id: addPcDialog
        title: qsTr("Add PC manually")
        property string label: qsTr("Enter the IP address of your host PC:")

        standardButtons: Dialog.Ok | Dialog.Cancel

        onOpened: {
            // Force keyboard focus on the textbox so keyboard navigation works
            editText.forceActiveFocus()
        }

        onClosed: {
            editText.clear()
        }

        onAccepted: {
            var address = editText.text.trim()
            if (address) {
                ComputerManager.addNewHostManually(address)
            }
        }

        ColumnLayout {
            spacing: 12

            Label {
                text: addPcDialog.label
                font.bold: true
            }

            TextField {
                id: editText
                placeholderText: qsTr("IP address or hostname")
                Accessible.name: placeholderText
                Layout.fillWidth: true
                focus: true

                Keys.onReturnPressed: {
                    addPcDialog.accept()
                }

                Keys.onEnterPressed: {
                    addPcDialog.accept()
                }
            }
        }
    }
}
