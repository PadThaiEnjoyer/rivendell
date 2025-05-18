import QtQuick
import Quickshell
import QtQuick.Layouts
import Quickshell.Wayland
import "../mpris" as Mpris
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
    color: "transparent"
    implicitHeight: 38

    RowLayout {
        Layout.fillHeight: true
        Layout.fillWidth: true

        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
        }

        Workspaces {
            bar: root
        }

        SysTray.SysTray {
            bar: root
        }

        //Mpris.Players {
        //    bar: root
        //}
    }

    RowLayout {
        anchors {
            top: parent.top
            bottom: parent.bottom
            right: parent.right
        }

        //Power {
        //    bar: root
        //}
    }
}
