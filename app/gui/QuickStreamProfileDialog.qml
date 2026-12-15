import QtQuick 2.9
import QtQuick.Controls 2.2
import QtQuick.Layouts 1.3
import QtQuick.Window 2.2

import StreamingPreferences 1.0
import SystemProperties 1.0
import SdlGamepadKeyNavigation 1.0
import "Velvet.js" as Velvet

NavigableDialog {
    id: profile
    title: qsTr("Streaming profile")
    width: Math.min(540, parent.width - 24)
    focus: true
    closePolicy: Popup.CloseOnEscape

    property bool settingsPageActive: false
    signal profileApplied()

    readonly property var resolutions: [
        { label: "720p", width: 1280, height: 720 },
        { label: "1080p", width: 1920, height: 1080 },
        { label: "1440p", width: 2560, height: 1440 },
        { label: "4K", width: 3840, height: 2160 }
    ]
    readonly property var frameRates: [30, 60, 90, 120, 144]
    readonly property int maxPixels: SystemProperties.maximumResolution.width * SystemProperties.maximumResolution.height

    property int resolutionIndex: 0
    property int fpsIndex: 0
    property int manualBitrate: 20000
    property bool autoBitrate: true
    property bool vsync: false
    property bool framePacing: false
    property bool hdr: false

    readonly property bool customResolution: resolutionIndex === resolutions.length
    readonly property bool customFps: fpsIndex === frameRates.length
    readonly property int streamWidth: customResolution ? Number(widthField.text) : resolutions[resolutionIndex].width
    readonly property int streamHeight: customResolution ? Number(heightField.text) : resolutions[resolutionIndex].height
    readonly property int streamFps: customFps ? Number(fpsField.text) : frameRates[fpsIndex]
    readonly property bool validMode: (!customResolution || (widthField.acceptableInput && heightField.acceptableInput))
                                      && (!customFps || fpsField.acceptableInput)
    readonly property bool modeChanged: streamWidth !== StreamingPreferences.width
                                        || streamHeight !== StreamingPreferences.height
                                        || streamFps !== StreamingPreferences.fps
    readonly property int defaultBitrate: validMode
        ? StreamingPreferences.getDefaultBitrate(streamWidth, streamHeight, streamFps, StreamingPreferences.enableYUV444)
        : manualBitrate
    readonly property int maximumBitrate: StreamingPreferences.unlockBitrate ? 500000 : 150000
    readonly property int bitrate: autoBitrate && modeChanged && validMode
        ? Math.min(defaultBitrate, maximumBitrate) : manualBitrate

    onAboutToShow: {
        const prefs = StreamingPreferences
        const preset = resolutions.findIndex(function(item) {
            return item.width === prefs.width && item.height === prefs.height
        })
        const fpsPreset = frameRates.indexOf(prefs.fps)
        widthField.text = String(prefs.width)
        heightField.text = String(prefs.height)
        fpsField.text = String(prefs.fps)
        resolutionIndex = preset < 0 ? resolutions.length : preset
        fpsIndex = fpsPreset < 0 ? frameRates.length : fpsPreset
        manualBitrate = prefs.bitrateKbps
        autoBitrate = prefs.autoAdjustBitrate
        vsync = prefs.enableVsync
        framePacing = prefs.framePacing
        hdr = prefs.enableHdr
        formScroll.contentY = 0
        SdlGamepadKeyNavigation.setUiNavMode(true)
    }

    onOpened: {
        const choice = resolutionChoices.itemAt(resolutionIndex)
        const focusTarget = choice.enabled ? choice : resolutionChoices.itemAt(resolutions.length)
        focusTarget.forceActiveFocus(Qt.TabFocusReason)
    }
    onAboutToHide: SdlGamepadKeyNavigation.setUiNavMode(settingsPageActive)

    onAccepted: {
        const prefs = StreamingPreferences
        const selectedBitrate = bitrate
        prefs.width = streamWidth
        prefs.height = streamHeight
        prefs.fps = streamFps
        prefs.bitrateKbps = selectedBitrate
        prefs.autoAdjustBitrate = autoBitrate
        prefs.enableVsync = vsync
        prefs.framePacing = framePacing
        if (SystemProperties.supportsHdr) {
            prefs.enableHdr = hdr
        }
        prefs.save()
        profileApplied()
    }

    header: Label {
        text: profile.title
        font.pixelSize: 20
        font.weight: Font.DemiBold
        color: Velvet.text
        leftPadding: profile.leftPadding
        rightPadding: profile.rightPadding
        topPadding: 18
    }

    contentItem: Flickable {
        id: formScroll
        implicitHeight: Math.min(form.implicitHeight, Math.max(80, profile.parent.height - 132))
        contentWidth: width
        contentHeight: form.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}

        Window.onActiveFocusItemChanged: {
            const item = Window.activeFocusItem
            for (let ancestor = item; ancestor; ancestor = ancestor.parent) {
                if (ancestor === form) {
                    const y = item.mapToItem(form, 0, 0).y
                    if (y < contentY) {
                        contentY = y
                    } else if (y + item.height > contentY + height) {
                        contentY = Math.min(contentHeight - height, y + item.height - height)
                    }
                    break
                }
            }
        }

        ColumnLayout {
            id: form
            width: formScroll.width - (formScroll.contentHeight > formScroll.height ? 12 : 0)
            spacing: 14

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Label {
                    text: qsTr("Resolution")
                    font.weight: Font.DemiBold
                    color: Velvet.text
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        id: resolutionChoices
                        model: profile.resolutions.length + 1
                        NavigableToolButton {
                            readonly property var preset: profile.resolutions[index]
                            text: preset ? preset.label : qsTr("Custom")
                            enabled: !preset || profile.maxPixels <= 0 || preset.width * preset.height <= profile.maxPixels
                            width: Math.max(54, implicitContentWidth + 22)
                            height: 34
                            emphasized: profile.resolutionIndex === index
                            Accessible.role: Accessible.RadioButton
                            Accessible.checkable: true
                            Accessible.checked: emphasized
                            onClicked: profile.resolutionIndex = index
                        }
                    }
                }

                RowLayout {
                    visible: profile.customResolution
                    TextField {
                        id: widthField
                        Layout.fillWidth: true
                        Accessible.name: qsTr("Width")
                        placeholderText: Accessible.name
                        inputMethodHints: Qt.ImhDigitsOnly
                        validator: IntValidator { bottom: 256; top: 8192 }
                    }
                    Label { text: "×"; color: Velvet.muted }
                    TextField {
                        id: heightField
                        Layout.fillWidth: true
                        Accessible.name: qsTr("Height")
                        placeholderText: Accessible.name
                        inputMethodHints: Qt.ImhDigitsOnly
                        validator: IntValidator { bottom: 256; top: 8192 }
                    }
                }
                Label {
                    visible: profile.customResolution && (!widthField.acceptableInput || !heightField.acceptableInput)
                    text: qsTr("Enter a width and height between 256 and 8192.")
                    Layout.fillWidth: true
                    color: Velvet.amber
                    wrapMode: Text.Wrap
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Label {
                    text: qsTr("Frame rate")
                    font.weight: Font.DemiBold
                    color: Velvet.text
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: profile.frameRates.length + 1
                        NavigableToolButton {
                            text: index < profile.frameRates.length ? qsTr("%1 FPS").arg(profile.frameRates[index]) : qsTr("Custom")
                            width: Math.max(54, implicitContentWidth + 22)
                            height: 34
                            emphasized: profile.fpsIndex === index
                            Accessible.role: Accessible.RadioButton
                            Accessible.checkable: true
                            Accessible.checked: emphasized
                            onClicked: profile.fpsIndex = index
                        }
                    }
                }
                TextField {
                    id: fpsField
                    visible: profile.customFps
                    Accessible.name: qsTr("Custom frame rate")
                    placeholderText: Accessible.name
                    inputMethodHints: Qt.ImhDigitsOnly
                    validator: IntValidator { bottom: 10; top: 9999 }
                }
                Label {
                    visible: profile.customFps && !fpsField.acceptableInput
                    text: qsTr("Enter a frame rate between 10 and 9999 FPS.")
                    Layout.fillWidth: true
                    color: Velvet.amber
                    wrapMode: Text.Wrap
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    Label {
                        text: qsTr("Bitrate")
                        font.weight: Font.DemiBold
                        color: Velvet.text
                        Layout.fillWidth: true
                    }
                    Label {
                        text: qsTr("%1 Mbps").arg((profile.bitrate / 1000).toLocaleString(Qt.locale(), "f", 1))
                        font.weight: Font.DemiBold
                        color: Velvet.focus
                    }
                }
                Slider {
                    Layout.fillWidth: true
                    Accessible.name: qsTr("Bitrate")
                    Accessible.description: qsTr("%1 Mbps").arg(value / 1000)
                    from: 500
                    to: profile.maximumBitrate
                    stepSize: 500
                    snapMode: Slider.SnapOnRelease
                    value: profile.bitrate
                    onMoved: {
                        const selectedBitrate = value
                        profile.autoBitrate = false
                        profile.manualBitrate = selectedBitrate
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Velvet.outline }

                VelvetCheckBox {
                    Layout.fillWidth: true
                    text: qsTr("Vertical sync (V-Sync)")
                    checked: profile.vsync
                    onToggled: profile.vsync = checked
                }
                VelvetCheckBox {
                    Layout.fillWidth: true
                    text: qsTr("Frame pacing")
                    enabled: profile.vsync
                    checked: enabled && profile.framePacing
                    onToggled: profile.framePacing = checked
                }
                VelvetCheckBox {
                    Layout.fillWidth: true
                    text: qsTr("Enable HDR")
                    enabled: SystemProperties.supportsHdr
                    checked: enabled && profile.hdr
                    onToggled: profile.hdr = checked
                }
                Label {
                    visible: !SystemProperties.supportsHdr
                    text: qsTr("HDR streaming is not supported on this PC.")
                    Layout.fillWidth: true
                    color: Velvet.muted
                    wrapMode: Text.Wrap
                }
            }
        }
    }

    footer: DialogButtonBox {
        alignment: Qt.AlignRight
        leftPadding: profile.leftPadding
        rightPadding: profile.rightPadding
        bottomPadding: 16
        spacing: 8
        background: Item {}

        NavigableToolButton {
            text: qsTr("Cancel")
            implicitWidth: Math.max(88, implicitContentWidth + 24)
            DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
        }
        NavigableToolButton {
            id: applyButton
            text: qsTr("Apply")
            font.weight: Font.DemiBold
            implicitWidth: Math.max(112, implicitContentWidth + 32)
            emphasized: true
            enabled: profile.validMode
            DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
            contentItem: Label {
                text: applyButton.text
                font: applyButton.font
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                color: applyButton.enabled ? Velvet.text : Velvet.muted
            }
        }
    }
}
