import QtQuick

Rectangle {
    id: root

    width: 10
    height: 10

    readonly property var gravity: 500

    property var ax: 0
    property var ay: gravity
    property var vx: 0
    property var vy: 0

    // https://en.wikipedia.org/wiki/Verlet_integration#Velocity_Verlet
    function update(dt) {
        const newX = x + vx * dt + 0.5 * ax * dt * dt;
        const newY = y + vy * dt + 0.5 * ay * dt * dt;

        const newax = 0;
        const neway = gravity;

        const newvx = vx + (ax + newax) * dt * 0.5;
        const newvy = vy + (ay + neway) * dt * 0.5;

        x = newX;
        y = newY;
        ax = newax;
        ay = neway;
        vx = newvx;
        vy = newvy;

        constrain();
    }

    function constrain() {
        ax -= x;
        ay -= y;
    }

    FrameAnimation {
        running: true
        onTriggered: root.update(frameTime)
    }
}
