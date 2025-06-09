import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import "bar" as Bar
import "notifs" as Notifs
import "launcher" as Launcher
import "screenshot" as Screenshot
import "lock" as Lock

ShellRoot {
    Bg {}

    Bar.Bar {
        id: bar
    }

    Notifs.NotifOverlay {
        bar: bar
    }

    Lock.Controller {}

    Screenshot.Controller {}

    Component.onCompleted: () => {
        Launcher.Controller.init();
    }
}
