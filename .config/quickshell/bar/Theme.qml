import QtQuick
import Quickshell
import QtQuick.Layouts
import "../"

MouseArea {
    id: root

    width: 26
    height: 26

    Image {
        anchors.fill: parent
        source: `/home/zac/assets/${Globals.isDarkTheme ? "sun" : "moon"}.png`
        smooth: false
    }

    onPressed: () => {
        Globals.isDarkTheme = !Globals.isDarkTheme;
    }
}
