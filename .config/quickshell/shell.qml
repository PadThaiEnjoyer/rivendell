import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import "bar" as Bar
import "notifs" as Notifs
import "launcher" as Launcher

ShellRoot {
    Bg {}
    Bar.Bar {
        id: bar
    }
    //Bar.TooltipOverlay {
    //    bar: bar
    //}
    Notifs.NotifOverlay {
        bar: bar
    }

    Component.onCompleted: Launcher.Controller.init()
}
