// This is all the behaviour and animations for the notification

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import "."

Item {
    id: root

    required property var notif
    property var screen: Qt.size(1920, 1080)

    signal dismissed

    enum AnimState {
        Intro,
        Inert,
        Flinging,
        Dismissing
    }
    property var state: Notif.Intro

    property var initialX: 200
    property var initialY: 100
    property var initialR: 45
    property var targetX: 0
    property var targetY: 0
    property var targetR: 0
    property var velocityX: 0
    property var velocityY: 0
    property var velocityR: 0

    FrameAnimation {
        function dampingVelocity(currentVelocity, delta) {
            const spring = 1.0;
            const damping = 0.1;
            const springForce = spring * delta;
            const dampingForce = -damping * currentVelocity;
            return currentVelocity + (springForce + dampingForce);
        }

        running: root.state != Notif.Inert
        onTriggered: {
            if (root.state == Notif.Intro) {
                const deltaX = root.targetX - display.x;
                const deltaY = root.targetY - display.y;
                const deltaR = root.targetR - display.rotation;

                root.velocityX = dampingVelocity(root.velocityX, deltaX);
                root.velocityY = dampingVelocity(root.velocityY, deltaY);
                root.velocityR = dampingVelocity(root.velocityR, deltaR);

                if (Math.abs(root.velocityX) < 0.01 && Math.abs(deltaX) < 1 && Math.abs(root.velocityY) < 0.01 && Math.abs(deltaY) < 1) {
                    root.state = Notif.Inert;
                    root.velocityX = 0;
                    root.velocityY = 0;
                    root.velocityR = 0;
                    display.x = root.targetX;
                    display.y = root.targetY;
                    display.rotation = root.targetR;
                }
            } else if (root.state == Notif.Flinging) {
                root.velocityY += -10000 * (1 / root.velocityX * 100) * frameTime;
                display.rotation = -root.velocityY / 20;

                knight.visible = true;
                knight.x += root.velocityX * frameTime;
                knight.y += root.velocityY * frameTime;
                knight.rotation += root.velocityR * frameTime;

                if (display.x > display.width || display.y > root.screen.height) {
                    root.dismissed();
                }
            } else if (root.state == Notif.Dismissing) {
                root.velocityX += frameTime * 20000;

                if (display.x > display.width) {
                    root.dismissed();
                }
            }

            display.x += root.velocityX * frameTime;
            display.y += root.velocityY * frameTime;
            display.rotation += root.velocityR * frameTime;
        }
    }

    implicitWidth: display.width
    implicitHeight: display.height
    anchors.fill: display

    NotifDisplay {
        id: display
        notif: root.notif
        x: root.initialX
        y: root.initialY
        rotation: root.initialR
        transformOrigin: Item.Right
    }
    Image {
        id: knight
        source: "/home/zac/assets/knight.png"
        x: width
        width: sourceSize.width * 10
        height: sourceSize.height * 10
        smooth: false
        visible: false
        Process {
            id: screamCmd
            command: ["play", "--no-show-progress", "~/assets/wilhelm-scream.ogg"]
        }
        onVisibleChanged: screamCmd.running = true
    }

    MouseArea {
        anchors.fill: display

        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onPressed: e => {}

        onPositionChanged: e => {
            if (e.buttons == Qt.LeftButton) {
                root.velocityY = -200;
                root.velocityX = -500;
                root.state = Notif.Flinging;
                root.notif.dismiss();
            }
        }

        onClicked: e => {
            if (e.button == Qt.RightButton) {
                root.state = Notif.Dismissing;
                root.notif.dismiss();
            }
        }
    }
}
