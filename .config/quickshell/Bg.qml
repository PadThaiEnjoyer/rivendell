import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Effects

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            property var modelData
            screen: modelData

            aboveWindows: false
            color: "transparent"
            anchors {
                top: true
                left: true
                bottom: true
                right: true
            }

            Image {
                id: bg
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                source: "rivendell-bg.png"
            }
            MultiEffect {
                source: bg
                anchors.fill: bg
                blurEnabled: true
                blurMax: 24
                blur: 1.0
            }

            Text {
                id: timetxt
                x: 730
                y: 280
                font.family: "GoMonoNerdFont"
                font.pointSize: 100
                font.bold: true
                color: "white"

                Process {
                    id: dateProc
                    command: ["date", "+%H %M"]
                    running: true
                    stdout: SplitParser {
                        onRead: data => timetxt.text = data
                    }
                }
                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: dateProc.running = true
                }
            }

            Image {
                id: mid
                scale: 1.1
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                source: "rivendell-mid.png"
            }

            Image {
                id: fg
                scale: 1.1
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                source: "rivendell-fg.png"

                Water {}
                Leaves {}
            }
            MultiEffect {
                source: fg
                anchors.fill: fg
                blurEnabled: true
                blurMax: 32
                blur: 1.0
            }

            MouseArea {
                anchors.fill: parent
                enabled: true
                hoverEnabled: true
                onPositionChanged: e => {
                    var x = (e.x / parent.width - 0.5) * 2;
                    mid.x = x * 2;
                    fg.x = x * 5;
                }
            }
        }
    }
}
