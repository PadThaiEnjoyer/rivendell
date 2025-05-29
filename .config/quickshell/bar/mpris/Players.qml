pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Services.Mpris
import "../.."
import ".."

MouseArea {
    id: root

    required property var window
    required property var bar

    hoverEnabled: true
    implicitWidth: column.implicitWidth + 10
    Layout.fillHeight: true

    acceptedButtons: Qt.RightButton

    onWheel: event => {
        event.accepted = true;
        if (MprisController.canChangeVolume) {
            root.activePlayer.volume = Math.max(0, Math.min(1, root.activePlayer.volume + (event.angleDelta.y / 120) * 0.05));
        }
    }

    readonly property var activePlayer: MprisController.activePlayer

    Item {
        id: widget
        anchors.fill: parent

        scale: tooltip.visible ? 0.92 : 1
        Behavior on scale {
            NumberAnimation {
                duration: 70
            }
        }

        EasingCurve {
            id: scaleCurve
            curve.type: Easing.Linear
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
                scaleIcon: false
                hoverEnabled: false
                enabled: MprisController.canGoPrevious
                onClicked: MprisController.previous()
            }

            ClickableIcon {
                implicitWidth: 26
                implicitHeight: 26
                Layout.leftMargin: -4
                Layout.rightMargin: -4
                image: `/home/zac/assets/${MprisController.isPlaying ? "pause" : "play"}.png`
                scaleIcon: false
                hoverEnabled: false
                enabled: MprisController.canTogglePlaying
                onClicked: MprisController.togglePlaying()
            }

            ClickableIcon {
                implicitWidth: 20
                implicitHeight: 20
                image: "/home/zac/assets/fastforward.png"
                scaleIcon: false
                hoverEnabled: false
                enabled: MprisController.canGoNext
                onClicked: MprisController.next()
            }
        }

        property Scope positionInfo: Scope {
            id: positionInfo

            property var player: root.activePlayer
            property int position: Math.floor(player.position)
            property int length: Math.floor(player.length)

            FrameAnimation {
                id: posTracker
                running: positionInfo.player.isPlaying && tooltip.visible
                onTriggered: positionInfo.player.positionChanged()
            }

            function timeStr(time: int): string {
                const seconds = time % 60;
                const minutes = Math.floor(time / 60);

                return `${minutes}:${seconds.toString().padStart(2, '0')}`;
            }
        }

        property var tooltip: PopupWindow {
            id: tooltip

            visible: root.containsMouse || tooltipMouseArea.containsMouse
            // To prevent immediately closing if the mouse goes over a tiny gap or something
            Behavior on visible {
                NumberAnimation {
                    duration: 100
                }
            }

            anchor.window: root.window
            anchor.rect.x: root.window.width - width
            anchor.rect.y: root.height

            Image {
                source: "/home/zac/assets/wood.png"
                smooth: false
                fillMode: Image.Tile
                anchors.fill: parent
            }

            width: 500
            height: 300

            FullheightLabel {
                visible: MprisController.activePlayer != null
                text: MprisController.activeTrack?.title ?? ""
            }

            FullheightLabel {
                visible: MprisController.activePlayer != null
                text: {
                    const artist = MprisController.activeTrack?.artist ?? "";
                    const album = MprisController.activeTrack?.album ?? "";

                    return artist + (album ? ` - ${album}` : "");
                }
            }

            Label {
                text: {
                    if (!MprisController.activePlayer)
                        return "No media playing";

                    return MprisController.activePlayer?.identity + " - " + positionInfo.timeStr(positionInfo.position) + " / " + positionInfo.timeStr(positionInfo.length);
                }
                font.family: "BigBlueTermPlusNerdFont"
                color: "#2F2D2D"
            }

            Rectangle {
                id: ttprect
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }

                color: "#30ceffff"
                implicitHeight: 8
                visible: MprisController.activePlayer != null

                Rectangle {
                    anchors {
                        left: parent.left
                        top: parent.top
                        bottom: parent.bottom
                    }

                    color: "#80ceffff"
                    width: parent.width * (root.activePlayer.position / root.activePlayer.length)
                }
            }

            Loader {
                active: tooltip.visible
                width: 500
                height: 300

                sourceComponent: ColumnLayout {
                    anchors.fill: parent

                    property var player: root.activePlayer

                    Connections {
                        target: MprisController

                        function onTrackChanged(reverse: bool) {
                            trackStack.updateTrack(reverse, false);
                        }
                    }

                    Item {
                        id: playerSelectorContainment
                        Layout.fillWidth: true
                        implicitHeight: playerSelector.implicitHeight + 20
                        implicitWidth: playerSelector.implicitWidth

                        Rectangle {
                            anchors.centerIn: parent
                            implicitWidth: 50
                            implicitHeight: 50
                            radius: 5
                            color: "#20ceffff"
                        }

                        RowLayout {
                            id: playerSelector
                            //ScrollView {
                            property Item selectedPlayerDisplay: null
                            onSelectedPlayerDisplayChanged: console.log(selectedPlayerDisplay)
                            x: parent.width / 2 - (selectedPlayerDisplay ? selectedPlayerDisplay.x + selectedPlayerDisplay.width / 2 : 0)
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(implicitWidth, playerSelectorContainment.width)

                            Behavior on x {
                                NumberAnimation {
                                    duration: 400
                                    easing.type: Easing.OutExpo
                                }
                            }

                            //RowLayout {
                            Repeater {
                                model: Mpris.players

                                MouseArea {
                                    required property MprisPlayer modelData
                                    readonly property bool selected: modelData == player
                                    onSelectedChanged: if (selected)
                                        playerSelector.selectedPlayerDisplay = this

                                    implicitWidth: childrenRect.width
                                    implicitHeight: childrenRect.height

                                    onClicked: MprisController.setActivePlayer(modelData)

                                    Item {
                                        implicitWidth: 50
                                        implicitHeight: 50

                                        Image {
                                            anchors.fill: parent
                                            anchors.margins: 0
                                            source: {
                                                const entry = DesktopEntries.byId(modelData.desktopEntry);
                                                console.log(`ent ${entry} id ${modelData.desktopEntry}`);
                                                return Quickshell.iconPath(entry?.icon);
                                            }

                                            sourceSize.width: 50
                                            sourceSize.height: 50
                                            cache: false
                                        }
                                    }
                                }
                                //}
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.bottomMargin: 20

                        Label {
                            anchors.centerIn: parent
                            text: root.activePlayer.identity
                            font.family: "BigBlueTermPlusNerdFont"
                            color: "#2F2D2D"
                        }
                    }

                    SlideView {
                        id: trackStack
                        Layout.fillWidth: true
                        implicitHeight: 100
                        clip: animating || (lastFlicked?.contentX ?? 0) != 0

                        // inverse of default tooltip margin - 1px for border
                        Layout.leftMargin: -4
                        Layout.rightMargin: -4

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
                                // in most cases this is ready around the same time as the background,
                                // but may take longer if the image is huge.
                                readonly property bool svReady: img.status === Image.Ready
                                contentWidth: width + 1
                                onDragStarted: trackStack.lastFlicked = this
                                onDragEnded: {
                                    //return;
                                    console.log(`dragend ${contentX}`);
                                    if (Math.abs(contentX) > 75) {
                                        if (contentX < 0)
                                            MprisController.previous();
                                        else if (contentX > 0)
                                            MprisController.next();
                                    }
                                }

                                ColumnLayout {
                                    id: trackContent
                                    width: flickable.width
                                    height: flickable.height

                                    Item {
                                        Layout.fillWidth: true
                                        implicitHeight: 302//img.implicitHeight
                                        implicitWidth: img.implicitWidth

                                        Image {
                                            id: img
                                            anchors.centerIn: parent
                                            source: track.artUrl ?? ""
                                            //height: 300
                                            //fillMode: Image.PreserveAspectFit
                                            cache: false
                                            asynchronous: true

                                            sourceSize.height: 300
                                            sourceSize.width: 300

                                            layer.enabled: true
                                            layer.effect: OpacityMask {
                                                cached: true
                                                maskSource: Rectangle {
                                                    width: img.width
                                                    height: img.height
                                                    radius: 5
                                                }
                                            }
                                        }
                                    }

                                    CenteredText {
                                        Layout.topMargin: 20
                                        text: track.title
                                        font.pointSize: albumLabel.font.pointSize + 1
                                    }

                                    CenteredText {
                                        id: albumLabel
                                        Layout.topMargin: 18
                                        text: track.album
                                        opacity: 0.8
                                    }

                                    CenteredText {
                                        Layout.topMargin: 20
                                        text: track.artist
                                    }

                                    Item {
                                        Layout.fillHeight: true
                                    }
                                }
                            }
                        }

                        readonly property real fromPos: trackStack.width * (trackStack.reverse ? -1 : 1)

                        // intentionally slightly faster than the background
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
                        Layout.fillHeight: true
                    }

                    Item {
                        Layout.fillWidth: true
                        implicitHeight: controlsRow.implicitHeight

                        RowLayout {
                            id: controlsRow
                            anchors.centerIn: parent

                            ClickableIcon {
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

                                Layout.leftMargin: 2
                                Layout.rightMargin: 2
                                implicitWidth: 24
                                implicitHeight: width
                                enabled: MprisController.loopSupported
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
                                image: "/home/zac/assets/fastforward.png"
                                mirror: true
                                Layout.leftMargin: 2
                                Layout.rightMargin: 2
                                implicitWidth: 32
                                implicitHeight: width
                                enabled: MprisController.canGoPrevious
                                onClicked: MprisController.previous()
                            }

                            ClickableIcon {
                                image: `/home/zac/assets/${MprisController.isPlaying ? "pause" : "play"}.png`
                                implicitWidth: 42
                                implicitHeight: width
                                enabled: MprisController.canTogglePlaying
                                onClicked: MprisController.togglePlaying()
                            }

                            ClickableIcon {
                                image: "/home/zac/assets/fastforward.png"
                                Layout.leftMargin: 2
                                Layout.rightMargin: 2
                                implicitWidth: 32
                                implicitHeight: width
                                enabled: MprisController.canGoNext
                                onClicked: MprisController.next()
                            }

                            ClickableIcon {
                                image: `/home/zac/assets/${MprisController.hasShuffle ? "shuffle" : "noshuffle"}.png`
                                Layout.leftMargin: 2
                                Layout.rightMargin: 2
                                implicitWidth: 24
                                implicitHeight: width
                                smooth: false
                                enabled: MprisController.shuffleSupported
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
                            color: "#2F2D2D"
                        }

                        MediaSlider {
                            id: slider
                            property bool bindSlider: true

                            property real boundAnimStart: 0
                            property real boundAnimFactor: 1
                            property real lastPosition: 0
                            property real lastLength: 0
                            property real boundPosition: {
                                const ppos = player.position / player.length;
                                const bpos = boundAnimStart;
                                return (ppos * boundAnimFactor) + (bpos * (1.0 - boundAnimFactor));
                            }

                            NumberAnimation {
                                id: boundAnim
                                target: slider
                                property: "boundAnimFactor"
                                from: 0
                                to: 1
                                duration: 600
                                easing.type: Easing.OutExpo
                            }

                            Connections {
                                target: player

                                function onPositionChanged() {
                                    if (false && player.position == 0 && slider.lastPosition != 0 && !boundAnim.running) {
                                        slider.boundAnimStart = slider.lastPosition / slider.lastLength;
                                        boundAnim.start();
                                    }

                                    slider.lastPosition = player.position;
                                    slider.lastLength = player.length;
                                }
                            }

                            Layout.fillWidth: true
                            enabled: player.canSeek
                            from: 0
                            to: 1

                            onPressedChanged: {
                                if (!pressed)
                                    player.position = value * player.length;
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
                            color: "#2F2D2D"
                        }
                    }
                }
            }

            MouseArea {
                id: tooltipMouseArea
                anchors.fill: parent
                enabled: tooltip.visible
                hoverEnabled: true
            }
        }
    }

    component FullheightLabel: Item {
        implicitHeight: fontmetrics.height
        implicitWidth: label.implicitWidth

        property alias text: label.text

        Label {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            font.family: "BigBlueTermPlusNerdFont"
            color: "#2F2D2D"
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
            color: "#2F2D2D"
        }
    }
}
