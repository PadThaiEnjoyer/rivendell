pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Scope {
    id: root

    //required property TooltipOverlay overlay
    required property var bar
    required property Item owner
    property bool isOpen: true
    //property alias isOpen: loader.active

    required property Item content
    onContentChanged: () => {
        content.parent = contentWrapper;
    }

    property alias width: popup.width
    property alias height: popup.height
    property alias color: popup.color

    PopupWindow {
        id: popup

        anchor.window: root.bar

        color: root.color

        Item {
            id: contentWrapper

            x: root.owner.x + root.owner.width / 2 - width / 2
            y: root.owner.y + root.owner.height
        }
    }
}
