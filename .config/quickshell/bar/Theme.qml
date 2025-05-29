import QtQuick
import Quickshell
import QtQuick.Layouts
import "../"

MouseArea {
    id: root

    width: 26
    height: 26

    hoverEnabled: true

    Image {
        anchors.fill: parent
        source: `/home/zac/assets/${Globals.isDarkTheme ? "sun" : "moon"}.png`
        smooth: false

        scale: root.containsMouse ? 0.9 : 1
        Behavior on scale {
            NumberAnimation {
                duration: 70
            }
        }
    }

    onPressed: () => {
        Globals.isDarkTheme = !Globals.isDarkTheme;
    }
}
