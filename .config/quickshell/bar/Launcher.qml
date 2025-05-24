import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import QtQuick.Layouts

MouseArea {
    id: root

    readonly property var launcherProc: Process {
        command: ["sh", "-c", `rofi -show drun -theme mytheme`]
        onExited: () => isOpen = false
    }
    property var isOpen: false

    implicitWidth: 26
    implicitHeight: 26

    Image {
        id: img
        anchors.fill: parent
        source: "/home/zac/assets/chi-ro.png"
        smooth: false
        scale: root.isOpen ? 1.2 : 1
        Behavior on scale {
            NumberAnimation {
                duration: 70
            }
        }
    }
    MultiEffect {
        source: img
        anchors.fill: img
        blur: 1.0
        brightness: 0.3
        blurEnabled: true
    }

    onPressed: () => {
        launcherProc.running = true;
        isOpen = true;
    }
}
