pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import QtQuick.Particles
import Qt5Compat.GraphicalEffects
import ".."
import "../components"

Singleton {
    property alias isOpen: persist.launcherOpen

    PersistentProperties {
        id: persist
        property bool launcherOpen: false
    }

    IpcHandler {
        target: "launcher"

        function open(): void {
            persist.launcherOpen = true;
        }

        function close(): void {
            persist.launcherOpen = false;
        }

        function toggle(): void {
            persist.launcherOpen = !persist.launcherOpen;
        }
    }

    LazyLoader {
        id: loader
        activeAsync: persist.launcherOpen

        PanelWindow {
            id: root

            anchors {
                left: true
                right: true
                top: true
                bottom: true
            }
            color: "transparent"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            WlrLayershell.namespace: "shell:launcher"

            Rectangle {
                anchors.centerIn: parent
                //height: 7 + searchContainer.implicitHeight + list.topMargin + list.bottomMargin + Math.min(list.contentHeight, list.delegateHeight * 10)
                Behavior on height {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                width: 700
                height: 700
                //color: Globals.isDarkTheme ? "#393536" : "#f3eac7"
                color: "transparent"

                Rectangle {
                    id: bg
                    anchors.centerIn: parent
                    anchors.fill: parent
                    color: "transparent"
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: e => {
                            const mpos = bg.mapToItem(water, e.x, e.y);
                            water.mousePos = Qt.vector2d(mpos.x, mpos.y);
                        }
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 50
                        anchors.centerIn: parent
                        color: "transparent"
                        Water {
                            id: water
                            anchors.fill: parent
                            mousePos: Qt.vector2d(-10000, -10000)
                        }
                    }
                }

                ShaderEffectSource {
                    id: mainSource
                    sourceItem: main
                }
                ShaderEffect {
                    id: mainShadered
                    anchors.fill: main
                    visible: false
                    property var source: mainSource
                    property var time: 0
                    property var waveAmplitude: 0.05
                    property var waveFreq: 4.0
                    fragmentShader: "root:/shaders/water.frag.qsb"
                }
                FrameAnimation {
                    onTriggered: () => {
                        mainShadered.time += frameTime;
                    }
                }
                OpacityMask {
                    anchors.fill: mainShadered
                    source: mainShadered
                    maskSource: bg
                }

                Rectangle {
                    id: main
                    opacity: 0
                    anchors.fill: bg
                    anchors.margins: 10
                    color: "transparent"

                    ColumnLayout {
                        anchors.right: parent.right
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 0

                        Rectangle {
                            id: searchContainer
                            Layout.fillWidth: true
                            //implicitHeight: search.implicitHeight + 20
                            opacity: 0
                            color: "#44ffffff"

                            TextInput {
                                id: search
                                Layout.fillWidth: true
                                color: "#F2F2F2"

                                font.family: "BigBlueTermPlusNerdFont"

                                focus: true
                                Keys.forwardTo: [list]
                                Keys.onEscapePressed: persist.launcherOpen = false

                                Keys.onPressed: event => {
                                    if (event.modifiers & Qt.ControlModifier) {
                                        if (event.key == Qt.Key_J) {
                                            list.currentIndex = list.currentIndex == list.count - 1 ? 0 : list.currentIndex + 1;
                                            event.accepted = true;
                                        } else if (event.key == Qt.Key_K) {
                                            list.currentIndex = list.currentIndex == 0 ? list.count - 1 : list.currentIndex - 1;
                                            event.accepted = true;
                                        }
                                    }
                                }

                                onAccepted: {
                                    if (list.currentItem) {
                                        list.currentItem.clicked(null);
                                    }
                                }

                                onTextChanged: {
                                    list.currentIndex = 0;
                                }
                            }
                        }

                        ListView {
                            id: list
                            Layout.fillWidth: true
                            //Layout.fillHeight: true
                            implicitHeight: contentItem.childrenRect.height
                            Layout.alignment: Qt.AlignTop | Qt.AlignVCenter
                            clip: true
                            //cacheBuffer: 0 // works around QTBUG-131106
                            //reuseItems: true
                            model: ScriptModel {
                                values: DesktopEntries.applications.values.map(object => {
                                    const stxt = search.text.toLowerCase();
                                    const ntxt = object.name.toLowerCase();
                                    let si = 0;
                                    let ni = 0;

                                    let matches = [];
                                    let startMatch = -1;

                                    for (let si = 0; si != stxt.length; ++si) {
                                        const sc = stxt[si];

                                        while (true) {
                                            // Drop any entries with letters that don't exist in order
                                            if (ni == ntxt.length)
                                                return null;

                                            const nc = ntxt[ni++];

                                            if (nc == sc) {
                                                if (startMatch == -1)
                                                    startMatch = ni;
                                                break;
                                            } else {
                                                if (startMatch != -1) {
                                                    matches.push({
                                                        index: startMatch,
                                                        length: ni - startMatch
                                                    });

                                                    startMatch = -1;
                                                }
                                            }
                                        }
                                    }

                                    if (startMatch != -1) {
                                        matches.push({
                                            index: startMatch,
                                            length: ni - startMatch + 1
                                        });
                                    }

                                    return {
                                        object: object,
                                        matches: matches
                                    };
                                }).filter(entry => entry !== null).sort((a, b) => {
                                    let ai = 0;
                                    let bi = 0;
                                    let s = 0;

                                    while (ai != a.matches.length && bi != b.matches.length) {
                                        const am = a.matches[ai];
                                        const bm = b.matches[bi];

                                        s = bm.length - am.length;
                                        if (s != 0)
                                            return s;

                                        s = am.index - bm.index;
                                        if (s != 0)
                                            return s;

                                        ++ai;
                                        ++bi;
                                    }

                                    s = a.matches.length - b.matches.length;
                                    if (s != 0)
                                        return s;

                                    s = a.object.name.length - b.object.name.length;
                                    if (s != 0)
                                        return s;

                                    return a.object.name.localeCompare(b.object.name);
                                }).map(entry => entry.object)

                                onValuesChanged: list.currentIndex = 0
                            }

                            add: Transition {
                                NumberAnimation {
                                    property: "opacity"
                                    from: 0
                                    to: 1
                                    duration: 100
                                }
                            }

                            displaced: Transition {
                                NumberAnimation {
                                    property: "y"
                                    duration: 200
                                    easing.type: Easing.OutCubic
                                }
                                NumberAnimation {
                                    property: "opacity"
                                    to: 1
                                    duration: 100
                                }
                            }

                            move: Transition {
                                NumberAnimation {
                                    property: "y"
                                    duration: 200
                                    easing.type: Easing.OutCubic
                                }
                                NumberAnimation {
                                    property: "opacity"
                                    to: 1
                                    duration: 100
                                }
                            }

                            remove: Transition {
                                NumberAnimation {
                                    property: "y"
                                    duration: 200
                                    easing.type: Easing.OutCubic
                                }
                                NumberAnimation {
                                    property: "opacity"
                                    to: 0
                                    duration: 100
                                }
                            }

                            highlight: Rectangle {
                                color: Globals.isDarkTheme ? "#20e0ffff" : "#11000000"
                            }
                            keyNavigationEnabled: true
                            keyNavigationWraps: true
                            highlightMoveVelocity: -1
                            highlightMoveDuration: 100
                            preferredHighlightBegin: list.topMargin
                            preferredHighlightEnd: list.height - list.bottomMargin
                            highlightRangeMode: ListView.ApplyRange
                            snapMode: ListView.SnapToItem

                            readonly property real delegateHeight: 32

                            delegate: MouseArea {
                                required property DesktopEntry modelData

                                implicitHeight: list.delegateHeight
                                implicitWidth: ListView.view.width

                                onClicked: {
                                    modelData.execute();
                                    persist.launcherOpen = false;
                                }

                                RowLayout {
                                    id: delegateLayout
                                    anchors {
                                        top: parent.top
                                        bottom: parent.bottom
                                        horizontalCenter: parent.horizontalCenter
                                    }

                                    IconImage {
                                        Layout.alignment: Qt.AlignVCenter
                                        Layout.rightMargin: 8
                                        asynchronous: true
                                        implicitSize: 32
                                        source: Quickshell.iconPath(modelData.icon)
                                    }
                                    Text {
                                        text: modelData.name
                                        font.family: "BigBlueTermPlusNerdFont"
                                        //color: Globals.isDarkTheme ? "#D6C8A6" : "#403D3B"
                                        color: "#F2F2F2"
                                        Layout.alignment: Qt.AlignVCenter
                                        font.pointSize: 16
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    function init() {
    }
}
