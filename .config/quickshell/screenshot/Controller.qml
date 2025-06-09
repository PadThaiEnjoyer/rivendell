pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import QtQuick.Particles
import Qt5Compat.GraphicalEffects
import "."
import "../components"

Scope {
    id: root
    property bool isOpen: false

    IpcHandler {
        target: "screenshot"

        function open() {
            root.isOpen = true;
        }

        function close() {
            root.isOpen = false;
        }

        function toggle() {
            root.isOpen = !root.isOpen;
        }
    }

    LazyLoader {
        active: root.isOpen
        Overlay {
            controller: root
        }
    }
}
