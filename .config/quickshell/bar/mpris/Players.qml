pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import "../.."
import ".."

MouseArea {
    id: root

    required property var window
    required property var bar

    readonly property var activePlayer: MprisController.activePlayer

    implicitWidth: column.implicitWidth + 10
    Layout.fillHeight: true

    acceptedButtons: Qt.RightButton
    onClicked: popup.visible = !popup.visible

    Item {
        id: widget
        anchors.fill: parent

        scale: popup.visible ? 0.92 : 1
        Behavior on scale {
            NumberAnimation {
                duration: 70
            }
        }

        implicitHeight: column.implicitHeight + 10

        RowLayout {
            id: column

            anchors {
                fill: parent
            }

            ClickableIcon {
                implicitWidth: 20
                implicitHeight: 20
                image: "/home/zac/assets/fastforward.png"
                mirror: true
                hoverEnabled: true
                enabled: MprisController.canGoPrevious
                onClicked: MprisController.previous()
                scale: containsMouse ? 0.9 : 1
                Behavior on scale {
                    NumberAnimation {
                        duration: 70
                    }
                }
            }

            ClickableIcon {
                implicitWidth: 26
                implicitHeight: 26
                Layout.leftMargin: -4
                Layout.rightMargin: -4
                image: `/home/zac/assets/${MprisController.isPlaying ? "pause" : "play"}.png`
                hoverEnabled: true
                enabled: MprisController.canTogglePlaying
                onClicked: MprisController.togglePlaying()
            }

            ClickableIcon {
                implicitWidth: 20
                implicitHeight: 20
                image: "/home/zac/assets/fastforward.png"
                hoverEnabled: true
                enabled: MprisController.canGoNext
                onClicked: MprisController.next()
                scale: containsMouse ? 0.9 : 1
                Behavior on scale {
                    NumberAnimation {
                        duration: 70
                    }
                }
            }
        }

        property Scope positionInfo: Scope {
            id: positionInfo

            property var player: root.activePlayer
            property int position: Math.floor(player.position)
            property int length: Math.floor(player.length)

            FrameAnimation {
                id: posTracker
                running: positionInfo.player.isPlaying && popup.visible
                onTriggered: positionInfo.player.positionChanged()
            }

            function timeStr(time: int): string {
                const seconds = time % 60;
                const minutes = Math.floor(time / 60);

                return `${minutes}:${seconds.toString().padStart(2, '0')}`;
            }
        }

        Connections {
            target: popup
            function onVisibleChanged() {
                root.window.focusable = popup.visible;
            }
        }
        PopupWindow {
            id: popup

            implicitWidth: 500
            implicitHeight: popupContent.implicitHeight + popupContent.anchors.margins * 2

            anchor.window: root.window
            anchor.rect.x: root.window.width
            anchor.rect.y: root.height

            color: "transparent"

            HyprlandFocusGrab {
                active: popup.visible
                windows: [popup]
            }
            contentItem {
                focus: true
                Keys.onEscapePressed: popup.visible = false
            }

            Rectangle {
                anchors.fill: parent
                clip: true
                color: "#824524"
                Item {
                    anchors.fill: parent
                    anchors.margins: 8
                    clip: true

                    Image {
                        scale: 10
                        anchors.fill: parent
                        source: "/home/zac/assets/wood.png"
                        smooth: false
                        fillMode: Image.Tile
                        opacity: 0.4
                    }
                }
            }

            ColumnLayout {
                id: popupContent

                anchors.fill: parent
                anchors.margins: 8

                Connections {
                    target: MprisController

                    function onTrackChanged(reverse: bool) {
                        trackStack.updateTrack(reverse, false);
                    }
                }

                Item {
                    id: playerSelectorContainment
                    Layout.fillWidth: true
                    implicitHeight: playerSelector.implicitHeight
                    implicitWidth: playerSelector.implicitWidth

                    Rectangle {
                        anchors.centerIn: parent
                        implicitWidth: 50
                        implicitHeight: 50
                        color: "#824524"
                    }

                    RowLayout {
                        id: playerSelector
                        property Item selectedPlayerDisplay: Mpris.players[0]
                        x: parent.width / 2 - (selectedPlayerDisplay ? selectedPlayerDisplay.x + selectedPlayerDisplay.width / 2 : 0)
                        anchors.verticalCenter: parent.verticalCenter

                        Behavior on x {
                            NumberAnimation {
                                duration: 400
                                easing.type: Easing.OutExpo
                            }
                        }

                        Repeater {
                            model: Mpris.players

                            MouseArea {
                                required property MprisPlayer modelData
                                readonly property bool selected: modelData == root.activePlayer
                                onSelectedChanged: () => {
                                    if (selected) {
                                        playerSelector.selectedPlayerDisplay = this;
                                    }
                                }

                                implicitWidth: childrenRect.width
                                implicitHeight: childrenRect.height

                                onClicked: MprisController.setActivePlayer(modelData)

                                Item {
                                    width: 50
                                    height: 50

                                    Image {
                                        anchors.fill: parent
                                        anchors.margins: 0
                                        source: {
                                            // So janky xD
                                            if (modelData.identity == "Brave") {
                                                return "/opt/brave-bin/product_logo_64.png";
                                            }
                                            if (modelData.identity.startsWith("MPD")) {
                                                return "/home/zac/assets/mpd.png";
                                            }
                                            const entry = DesktopEntries.byId(modelData.desktopEntry);
                                            return Quickshell.iconPath(entry?.icon);
                                        }
                                        smooth: false

                                        sourceSize.width: 50
                                        sourceSize.height: 50
                                        cache: false
                                    }
                                }
                            }
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.topMargin: 8
                    Layout.bottomMargin: 16
                    Label {
                        anchors.centerIn: parent
                        text: root.activePlayer.identity
                        font.family: "BigBlueTermPlusNerdFont"
                        color: "white"
                    }
                }

                SlideView {
                    id: trackStack
                    Layout.fillWidth: true
                    implicitHeight: 100
                    clip: animating || (lastFlicked?.contentX ?? 0) != 0

                    property Flickable lastFlicked
                    property bool reverse: false

                    Component.onCompleted: updateTrack(false, true)

                    function updateTrack(reverse: bool, immediate: bool) {
                        this.reverse = reverse;
                        this.replace(trackComponent, {
                            track: MprisController.activeTrack
                        }, immediate);
                    }

                    property var trackComponent: Component {
                        Flickable {
                            id: flickable
                            required property var track
                            readonly property bool svReady: img.status === Image.Ready
                            contentWidth: width + 1
                            onDragStarted: trackStack.lastFlicked = this
                            onDragEnded: {
                                if (Math.abs(contentX) > 75) {
                                    if (contentX < 0)
                                        MprisController.previous();
                                    else if (contentX > 0)
                                        MprisController.next();
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                spacing: 8

                                Rectangle {
                                    Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
                                    implicitHeight: 128
                                    implicitWidth: 128
                                    color: "transparent"

                                    Image {
                                        id: img
                                        anchors.fill: parent
                                        fillMode: Image.PreserveAspectCrop
                                        visible: flickable.track.artUrl != ""
                                        source: flickable.track.artUrl
                                        cache: false
                                        asynchronous: true
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter

                                    Label {
                                        text: flickable.track.title
                                        font.pointSize: albumLabel.font.pointSize + 1
                                        font.family: "BigBlueTermPlusNerdFont"
                                        color: "white"
                                        elide: Text.ElideRight
                                        Layout.maximumWidth: Math.min(300, implicitWidth)
                                    }

                                    Label {
                                        id: albumLabel
                                        text: flickable.track.album
                                        opacity: 0.8
                                        font.family: "BigBlueTermPlusNerdFont"
                                        color: "white"
                                        Layout.maximumWidth: Math.min(300, implicitWidth)
                                    }

                                    Label {
                                        text: flickable.track.artist
                                        opacity: 0.8
                                        font.family: "BigBlueTermPlusNerdFont"
                                        color: "white"
                                        Layout.maximumWidth: Math.min(300, implicitWidth)
                                    }
                                }
                            }
                        }
                    }

                    readonly property real fromPos: trackStack.width * (trackStack.reverse ? -1 : 1)

                    enterTransition: PropertyAnimation {
                        property: "x"
                        from: trackStack.fromPos
                        to: 0
                        duration: 350
                        easing.type: Easing.OutExpo
                    }
                    exitTransition: PropertyAnimation {
                        property: "x"
                        to: target.x - trackStack.fromPos
                        duration: 350
                        easing.type: Easing.OutExpo
                    }
                }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: controlsRow.implicitHeight

                    RowLayout {
                        id: controlsRow
                        anchors.centerIn: parent

                        ClickableIcon {
                            Layout.leftMargin: 2
                            Layout.rightMargin: 2
                            implicitWidth: 24
                            implicitHeight: 24
                            enabled: MprisController.loopSupported
                            image: {
                                switch (MprisController.loopState) {
                                case MprisLoopState.None:
                                    return "/home/zac/assets/repeat-off.png";
                                case MprisLoopState.Playlist:
                                    return "/home/zac/assets/repeat.png";
                                case MprisLoopState.Track:
                                    return "/home/zac/assets/repeat-once.png";
                                }
                            }
                            onClicked: {
                                let target = MprisLoopState.None;
                                switch (MprisController.loopState) {
                                case MprisLoopState.None:
                                    target = MprisLoopState.Playlist;
                                    break;
                                case MprisLoopState.Playlist:
                                    target = MprisLoopState.Track;
                                    break;
                                case MprisLoopState.Track:
                                    target = MprisLoopState.None;
                                    break;
                                }
                                MprisController.setLoopState(target);
                            }
                        }

                        ClickableIcon {
                            Layout.leftMargin: 2
                            Layout.rightMargin: 2
                            implicitWidth: 32
                            implicitHeight: 32
                            enabled: MprisController.canGoPrevious
                            image: "/home/zac/assets/fastforward.png"
                            mirror: true
                            onClicked: MprisController.previous()
                        }

                        ClickableIcon {
                            implicitWidth: 42
                            implicitHeight: 42
                            enabled: MprisController.canTogglePlaying
                            image: `/home/zac/assets/${MprisController.isPlaying ? "pause" : "play"}.png`
                            onClicked: MprisController.togglePlaying()
                        }

                        ClickableIcon {
                            Layout.leftMargin: 2
                            Layout.rightMargin: 2
                            implicitWidth: 32
                            implicitHeight: 32
                            enabled: MprisController.canGoNext
                            image: "/home/zac/assets/fastforward.png"
                            onClicked: MprisController.next()
                        }

                        ClickableIcon {
                            Layout.leftMargin: 2
                            Layout.rightMargin: 2
                            implicitWidth: 24
                            implicitHeight: 24
                            enabled: MprisController.shuffleSupported
                            image: `/home/zac/assets/${MprisController.hasShuffle ? "shuffle" : "noshuffle"}.png`
                            onClicked: MprisController.setShuffle(!MprisController.hasShuffle)
                        }
                    }
                }

                RowLayout {
                    Layout.margins: 5

                    Label {
                        Layout.preferredWidth: lengthLabel.implicitWidth
                        text: positionInfo.timeStr(positionInfo.position)
                        font.family: "BigBlueTermPlusNerdFont"
                        color: "white"
                    }

                    Slider {
                        id: slider

                        property bool bindSlider: true

                        property real boundAnimStart: 0
                        property real boundAnimFactor: 1
                        property real lastPosition: 0
                        property real lastLength: 0
                        property real boundPosition: {
                            const ppos = positionInfo.player.position / positionInfo.player.length;
                            const bpos = boundAnimStart;
                            return (ppos * boundAnimFactor) + (bpos * (1.0 - boundAnimFactor));
                        }

                        Layout.fillWidth: true
                        enabled: root.activePlayer.canSeek
                        from: 0
                        to: 1

                        background: Rectangle {
                            x: slider.leftPadding
                            y: slider.topPadding + slider.availableHeight / 2 - height / 2
                            implicitHeight: 24
                            width: slider.availableWidth
                            height: implicitHeight
                            color: "#824524"

                            Rectangle {
                                anchors.margins: 8
                                x: anchors.leftMargin
                                y: anchors.topMargin
                                width: slider.visualPosition * (parent.width - anchors.leftMargin - anchors.rightMargin)
                                height: parent.height - anchors.topMargin - anchors.bottomMargin
                                color: "#8D804B"
                            }
                        }

                        handle: Rectangle {
                            x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                            y: slider.topPadding + slider.availableHeight / 2 - height / 2
                            implicitWidth: 16
                            implicitHeight: 16
                            rotation: 45
                            color: "#8D804B"
                        }

                        Connections {
                            target: positionInfo.player

                            function onPositionChanged() {
                                slider.lastPosition = root.activePlayer.position;
                                slider.lastLength = root.activePlayer.length;
                            }
                        }

                        onPressedChanged: () => {
                            if (!pressed)
                                root.activePlayer.position = value * root.activePlayer.length;
                            bindSlider = !pressed;
                        }

                        Binding {
                            when: slider.bindSlider
                            slider.value: slider.boundPosition
                        }
                    }

                    Label {
                        id: lengthLabel
                        text: positionInfo.timeStr(positionInfo.length)
                        font.family: "BigBlueTermPlusNerdFont"
                        color: "white"
                    }
                }
            }
        }
    }

    component CenteredText: Item {
        Layout.fillWidth: true

        property alias text: label.text
        property alias font: label.font

        Label {
            id: label
            visible: text != ""
            anchors.centerIn: parent
            elide: Text.ElideRight
            width: Math.min(parent.width - 20, implicitWidth)
            font.family: "BigBlueTermPlusNerdFont"
            color: "white"
        }
    }
}
