pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "." as Launcher

Scope {
    id: root
    property bool isOpen: false

    IpcHandler {
        target: "launcher"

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
        Launcher.Overlay {
            controller: root
        }
    }
}
