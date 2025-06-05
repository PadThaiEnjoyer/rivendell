import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

Scope {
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
