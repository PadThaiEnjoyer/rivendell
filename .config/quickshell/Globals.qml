pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string assetsdir: "/home/zac/assets"

    readonly property var getThemeProc: Process {
        running: true
        command: ["gsettings", "get", "org.gnome.desktop.interface", "color-scheme"]
        stdout: SplitParser {
            onRead: data => root.isDarkTheme = data == "'prefer-dark'"
        }
    }
    property var isDarkTheme: false
    readonly property var kittenThemeProc: Process {
        command: ["kitten", "theme", "--reload-in=all", `"Gruvbox ${root.isDarkTheme ? "Dark" : "Light"} Soft"`]
    }
    readonly property var gtk4ThemeProc: Process {
        command: ["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", `"prefer-${root.isDarkTheme ? "dark" : "light"}"`]
    }
    readonly property var gtk3ThemeProc: Process {
        command: ["gsettings", "set", "org.gnome.desktop.interface", "gtk-theme", `"Adwaita${root.isDarkTheme ? "-dark" : ""}"`]
    }
    onIsDarkThemeChanged: () => {
        kittenThemeProc.command = ["kitten", "theme", "--reload-in=all", `Gruvbox ${root.isDarkTheme ? "Dark" : "Light"} Soft`];
        kittenThemeProc.running = true;
        gtk4ThemeProc.command = ["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", `"prefer-${root.isDarkTheme ? "dark" : "light"}"`];
        gtk4ThemeProc.running = true;
        gtk3ThemeProc.command = ["gsettings", "set", "org.gnome.desktop.interface", "gtk-theme", `"Adwaita${root.isDarkTheme ? "-dark" : ""}"`];
        gtk3ThemeProc.running = true;
    }

    readonly property var colors: QtObject {
        readonly property color bar: "#30c0ffff"
        readonly property color barOutline: "#50ffffff"
        readonly property color widget: "#25ceffff"
        readonly property color widgetActive: "#80ceffff"
        readonly property color widgetOutline: "#40ffffff"
        readonly property color widgetOutlineSeparate: "#20ffffff"
        readonly property color separator: "#60ffffff"
    }

    readonly property var popoutXCurve: EasingCurve {
        curve.type: Easing.OutQuint
    }

    readonly property var popoutYCurve: EasingCurve {
        curve.type: Easing.InQuart
    }

    function interpolateColors(x: real, a: color, b: color): color {
        const xa = 1.0 - x;
        return Qt.rgba(a.r * xa + b.r * x, a.g * xa + b.g * x, a.b * xa + b.b * x, a.a * xa + b.a * x);
    }
}
