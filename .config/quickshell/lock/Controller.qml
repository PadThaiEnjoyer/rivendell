pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

Scope {
    IpcHandler {
        target: "lockscreen"

        function lock(): void {
            lock.locked = true;
        }
    }

    WlSessionLock {
        id: lock
        locked: false

        WlSessionLockSurface {
            id: lockSurface
            color: "transparent"
            LockSurface {
                anchors.fill: parent
                screen: lockSurface.screen
                context: lockContext
            }
        }
    }

    LockContext {
        id: lockContext
        onUnlocked: lock.locked = false
    }
}
