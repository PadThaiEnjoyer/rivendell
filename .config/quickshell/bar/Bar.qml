import QtQuick
import QtQuick.Effects
import Quickshell
import QtQuick.Layouts
import Quickshell.Wayland
import "mpris" as Mpris
import "systray" as SysTray

PanelWindow {
    id: root

    property var modelData

    WlrLayershell.namespace: "shell:bar"
    anchors {
        top: true
        left: true
        right: true
    }
    exclusiveZone: 48
    implicitHeight: 256
    color: "transparent"
    mask: barRegion

    Region {
        id: barRegion
        width: bar.width
        height: bar.height
    }

    Item {
        id: bar

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }

        implicitHeight: 48

        Rectangle {
            anchors {
                top: parent.top
                bottom: parent.bottom
                left: parent.left
            }

            implicitWidth: left.width + left.anchors.leftMargin + left.anchors.rightMargin
            implicitHeight: left.height
            color: "#3B253F"

            Rectangle {
                z: -1
                anchors.fill: parent
                color: "#BE850E"
                anchors.margins: -4
            }
            Image {
                width: 16 * 6
                height: 4 * 6
                anchors.top: parent.bottom
                anchors.left: parent.left
                source: "/home/zac/assets/bar-decor.png"
                smooth: false
            }

            RowLayout {
                id: left

                anchors {
                    top: parent.top
                    bottom: parent.bottom
                    left: parent.left
                    leftMargin: 7
                    rightMargin: 7
                }

                spacing: 12

                Launcher {}

                Workspaces {
                    bar: root
                }

                SysTray.SysTray {
                    bar: root
                }
            }
        }

        Rectangle {
            anchors {
                top: parent.top
                bottom: parent.bottom
                right: parent.right
            }

            implicitWidth: right.width + right.anchors.leftMargin + right.anchors.rightMargin
            implicitHeight: right.height
            color: "#3B253F"

            Rectangle {
                z: -1
                anchors.fill: parent
                color: "#BE850E"
                anchors.margins: -4
            }
            Image {
                width: 16 * 6
                height: 4 * 6
                anchors.top: parent.bottom
                anchors.right: parent.right
                source: "/home/zac/assets/bar-decor.png"
                smooth: false
                mirror: true
            }

            RowLayout {
                id: right

                anchors {
                    top: parent.top
                    bottom: parent.bottom
                    right: parent.right
                    leftMargin: 7
                    rightMargin: 7
                }

                spacing: 12

                Mpris.Players {
                    bar: root
                }

                Theme {}

                Power {
                    id: power
                    bar: root
                }
            }
        }
    }
}
