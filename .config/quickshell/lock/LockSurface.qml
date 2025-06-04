pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Controls.Fusion
import Quickshell.Wayland
import Quickshell
import Quickshell.Io
import QtQuick

Rectangle {
    id: root
    required property ShellScreen screen
    required property LockContext context

    visible: screencopy.hasContent

    color: "black"

    Image {
        id: chest
        anchors.centerIn: parent
        source: "/home/zac/assets/chest.png"
        sourceClipRect: Qt.rect(32, 0, 32, 32)
        smooth: false
        height: width

        // Rectangles
        RowLayout {
            visible: passwordBox.enabled
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 31
            spacing: 31
            Repeater {
                model: 6
                delegate: Rectangle {
                    id: r
                    required property var modelData
                    color: "#6BCBF3"
                    implicitWidth: 31
                    implicitHeight: 31
                    MultiEffect {
                        source: parent
                        anchors.fill: parent
                        brightness: passwordBox.length > r.modelData ? 0.7 : 0
                        blur: passwordBox.length > r.modelData ? 2.0 : 0
                        blurEnabled: true
                    }
                }
            }
        }

        ColumnLayout {
            anchors {
                horizontalCenter: parent.horizontalCenter
                top: parent.verticalCenter
            }

            Label {
                visible: root.context.showFailure
                text: "Incorrect password"
                color: "red"
            }
        }

        ScreencopyView {
            id: screencopy
            anchors.centerIn: parent
            captureSource: root.screen
            height: width * (16 / 9) // Width is animated below
        }

        Image {
            id: chestInFront
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: parent.width / 2
            source: "/home/zac/assets/chest.png"
            sourceClipRect: Qt.rect(32, 16, 32, 16)
            smooth: false
            visible: false
            z: 9999
        }
    }

    // Screencopy anim
    NumberAnimation {
        target: screencopy
        property: "width"
        from: 1920
        to: 250
        duration: 700
        easing.type: Easing.OutBack
        easing.overshoot: 0.9
        running: true
    }
    SequentialAnimation {
        id: screencopyAnim
        running: true
        NumberAnimation {
            target: screencopy
            property: "anchors.verticalCenterOffset"
            to: -150
            duration: 500
            easing.type: Easing.OutBounce
        }
        PauseAnimation {
            duration: 200
        }
        PropertyAction {
            target: chestInFront
            property: "visible"
            value: true
        }
        NumberAnimation {
            target: screencopy
            property: "anchors.verticalCenterOffset"
            to: 100
            duration: 300
            easing.type: Easing.Linear
        }
    }

    // Chest anim
    SequentialAnimation {
        id: chestAnim
        running: true
        NumberAnimation {
            target: chest
            property: "width"
            from: 2000
            to: 500
            duration: 500
            easing.type: Easing.OutBack
            running: true
        }
        PauseAnimation {
            duration: 500
        }
        PropertyAction {
            target: chest
            property: "sourceClipRect.x"
            value: 0
        }
        PropertyAction {
            target: chestInFront
            property: "visible"
            value: false
        }
        PropertyAction {
            target: screencopy
            property: "visible"
            value: false
        }
        NumberAnimation {
            onStarted: screencopy.visible = false
            target: chest
            property: "anchors.verticalCenterOffset"
            to: 50
            duration: 100
            easing.type: Easing.OutBack
        }
        NumberAnimation {
            target: chest
            property: "anchors.verticalCenterOffset"
            to: 0
            duration: 100
            easing.type: Easing.OutBack
        }
    }

    TextField {
        id: passwordBox

        implicitWidth: 400
        font.pointSize: 50
        color: "transparent"
        cursorVisible: false
        background: Rectangle {
            color: "transparent"
        }

        focus: true
        enabled: !screencopyAnim.running && !chestAnim.running && !root.context.unlockInProgress
        opacity: 0
        echoMode: TextInput.Password
        inputMethodHints: Qt.ImhSensitiveData

        onAccepted: () => {
            root.context.currentText = text;
            root.context.tryUnlock();
        }

        Connections {
            target: root.context
            function onUnlockInProgressChanged() {
                if (root.context.unlockInProgress == false) {
                    passwordBox.text = "";
                }
            }
        }
    }

    // Button {
    //     text: "Its not working, let me out"
    //     onClicked: context.unlocked()
    // }
}
