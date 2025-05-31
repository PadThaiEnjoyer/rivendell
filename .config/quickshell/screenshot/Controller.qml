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
    property alias isOpen: persist.isOpen

    PersistentProperties {
        id: persist
        property bool isOpen: false
    }

    IpcHandler {
        target: "screenshot"

        function open(): void {
            persist.isOpen = true;
        }

        function close(): void {
            persist.isOpen = false;
        }

        function toggle(): void {
            persist.isOpen = !persist.isOpen;
        }
    }

    LazyLoader {
        activeAsync: persist.isOpen

        PanelWindow {
            id: root

            exclusionMode: ExclusionMode.Ignore
            anchors {
                left: true
                right: true
                top: true
                bottom: true
            }
            color: "transparent"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            WlrLayershell.namespace: "shell:screenshot"

            contentItem {
                focus: true
                Keys.onEscapePressed: persist.isOpen = false
                Keys.onEnterPressed: persist.isOpen = false
            }

            readonly property var screenW: 1920
            readonly property var screenH: 1080

            property var left: 0
            property var top: 0
            property var right: 0
            property var bottom: 0

            Canvas {
                id: canvas
                anchors.fill: parent

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.fillStyle = "#44000000";

                    //bg
                    ctx.fillRect(0, 0, root.width, root.height);

                    //rect
                    ctx.clearRect(root.left, root.top, root.right - root.left, root.bottom - root.top);
                }
            }

            MouseArea {
                anchors.fill: parent

                Rope2 {
                    id: topLeftRope
                    anchors.fill: parent
                    start: Qt.vector2d(0, 0)
                    end: Qt.vector2d(0, 0)
                }
                // Rope2 {
                //     anchors.fill: parent
                //     start: Qt.vector2d(root.implicitWidth, 0)
                //     end: Qt.vector2d(1920 / 2, 1080 / 2)
                // }

                onPressed: e => {
                    root.left = e.x;
                    root.top = e.y;
                    root.right = e.x;
                    root.bottom = e.y;
                }
                onPositionChanged: e => {
                    if (e.x > root.left) {
                        root.right = e.x;
                    } else {
                        root.left = e.x;
                    }

                    if (e.y > root.top) {
                        root.bottom = e.y;
                    } else {
                        root.top = e.y;
                    }
                }
            }

            onLeftChanged: () => {
                canvas.requestPaint();
                topLeftRope.start = Qt.vector2d(0, 0);
                topLeftRope.end = Qt.vector2d(left, top);
            }
            onTopChanged: () => {
                canvas.requestPaint();
                topLeftRope.start = Qt.vector2d(left, top);
                topLeftRope.end = Qt.vector2d(left, top);
            }
            onRightChanged: () => {
                canvas.requestPaint();
            }
            onBottomChanged: () => {
                canvas.requestPaint();
            }

            onWidthChanged: () => {
                left = width / 2;
                right = width / 2;
            }
            onHeightChanged: () => {
                top = height / 2;
                bottom = height / 2;
            }
        }
    }
}
