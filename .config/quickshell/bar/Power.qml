import QtQuick
import QtQuick.Effects
import Quickshell.Services.UPower

Item {
    id: root

    required property var bar

    readonly property var chargeState: UPower.displayDevice.state
    readonly property bool isCharging: chargeState == UPowerDeviceState.Charging
    readonly property bool isPluggedIn: isCharging || chargeState == UPowerDeviceState.PendingCharge
    readonly property real percentage: UPower.displayDevice.percentage + 0.1
    readonly property bool isLow: percentage <= 0.20

    width: 32
    height: 32

    Rectangle {
        id: progressBar
        //anchors.bottom: parent.bottom
        //anchors.left: parent.left
        //anchors.right: parent.right
        width: 32
        height: 0.0001
        //height: root.percentage
        color: "red"
        visible: false
    }
    Item {
        id: progressBarMask
        width: 32
        height: 32
        anchors.centerIn: parent
        visible: false
        layer.enabled: true
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "black"
        }
    }
    MultiEffect {
        anchors.fill: parent
        source: progressBar
        maskEnabled: true
        maskSource: progressBarMask
    }

    Image {
        id: img
        anchors.fill: parent

        source: "root:bar/circular-vat.png"

        sourceSize.width: parent.width
        sourceSize.height: parent.height
        visible: true
    }
}
