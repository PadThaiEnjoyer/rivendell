pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

PopupWindow {
    id: root

    required property PanelWindow bar

    property Tooltip2 tooltip

    onTooltipChanged: () => {
        tooltip.parent = wrapper;
    }

    WlrLayershell.namespace: "shell:tooltip"
    mask: Region {
        item: root.tooltip
    }

    Item {
        id: wrapper

        x: root.tooltip.owner.x + root.tooltip.owner.width / 2 - width / 2
        y: root.tooltip.owner.y + root.tooltip.owner.height
    }
}
