import QtQuick

Rectangle {
    id: root

    width: 10
    height: 10

    readonly property var gravity: 500

    property var accelX: 0
    property var accelY: gravity
    property var velocityX: 0
    property var velocityY: 0

    // https://en.wikipedia.org/wiki/Verlet_integration#Velocity_Verlet
    function update(deltaTime) {
        console.log(deltaTime);
        const newX = x + velocityX * deltaTime + accelX * deltaTime * deltaTime * 0.5;
        const newY = y + velocityY * deltaTime + accelY * deltaTime * deltaTime * 0.5;
        const newAccelX = 0;
        const newAccelY = gravity;
        const newVelocityX = velocityX + (accelX + newAccelX) * deltaTime * 0.5;
        const newVelocityY = velocityY + (accelY + newAccelY) * deltaTime * 0.5;
        x = newX;
        y = newY;
        accelX = newAccelX;
        accelY = newAccelY;
        velocityX = newVelocityX;
        velocityY = newVelocityY;
    }

    FrameAnimation {
        running: true
        onTriggered: root.update(frameTime)
    }
}
