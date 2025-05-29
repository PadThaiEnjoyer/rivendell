pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets

MouseArea {
    id: root

    required property var bar

    width: 24
    height: 24
    hoverEnabled: true

    property var node: Pipewire.defaultAudioSink
    PwObjectTracker {
        objects: [root.node]
    }

    Image {
        anchors.fill: parent
        source: "/home/zac/assets/audio.png"
        smooth: false
    }

    LazyLoader {
        id: popupLoader

        active: root.containsMouse

        PopupWindow {
            id: popup

            visible: true
            anchor.window: root.bar
            width: 128
            height: 24
            Connections {
                target: root
                function onXChanged() {
                    popup.updatePos();
                }
            }
            Component.onCompleted: updatePos()
            function updatePos() {
                const pos = root.mapToGlobal(root.width / 2 - popup.width / 2, root.height);
                popup.anchor.rect.x = pos.x;
                popup.anchor.rect.y = pos.y;
            }

            MouseArea {
                id: popupMouseArea
                anchors.fill: parent
                hoverEnabled: true
            }

            Rectangle {
                anchors.fill: parent
                color: "#BE850E"
            }
            Rectangle {
                anchors.fill: parent
                color: "#3B253F"
                anchors.margins: 4

                Slider {
                    anchors.fill: parent
                    value: root.node.audio.volume
                    onValueChanged: root.node.audio.volume = value
                }
            }
        }
    }
}
