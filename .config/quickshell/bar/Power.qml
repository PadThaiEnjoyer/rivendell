import QtQuick
import QtQuick.Effects
import Quickshell.Services.UPower
import Qt5Compat.GraphicalEffects

Item {
    id: root

    required property var bar

    readonly property var chargeState: UPower.displayDevice.state
    readonly property bool isCharging: chargeState == UPowerDeviceState.Charging
    readonly property bool isPluggedIn: isCharging || chargeState == UPowerDeviceState.PendingCharge
    readonly property real percentage: UPower.displayDevice.percentage + 0.7
    readonly property bool isLow: percentage <= 0.20

    width: 32
    height: 32

    //Image {
    //    id: img
    //    source: "/home/zac/assets/battery.png"
    //    smooth: false
    //    anchors.fill: parent
    //}

    Rectangle {
        id: progressBar
        anchors.fill: parent
        color: "#99000000"
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: root.percentage * parent.height
            color: "#EEA939"
        }
        visible: false
    }

    Image {
        id: mask
        source: "/home/zac/assets/battery-mask.png"
        smooth: false
        anchors.fill: parent
        visible: false
    }

    OpacityMask {
        anchors.fill: parent
        source: progressBar
        maskSource: mask
    }
}
