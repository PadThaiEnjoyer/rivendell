pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

Rectangle {
    id: root

    color: "transparent"
    clip: false

    required property vector2d mousePos
    readonly property var gravity: 0
    property var segmentLen
    readonly property var bodies: Array(42).fill(undefined)
    readonly property Component physicsBody: PathLine {
        property vector2d pos
        property vector2d targetPos
        property vector2d prevPos: pos
        property vector2d acc

        x: pos.x
        y: pos.y
    }

    Shape {
        id: shape
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            id: path
            capStyle: ShapePath.RoundCap
            strokeColor: "#F2F2F2"
            strokeWidth: 8
            fillColor: "#6ACEF2"
        }
        visible: false
    }
    ShaderEffectSource {
        id: shapeSource
        sourceItem: shape
    }
    ShaderEffect {
        anchors.fill: parent
        visible: true
        property var source: shapeSource
        property var pixelSize: 0.02
        fragmentShader: "root:/shaders/pixel.frag.qsb"
    }

    Component.onCompleted: () => {
        const radius = root.width * 0.5;
        const inc = Math.PI * 2.0 / root.bodies.length;

        // Cosine rule
        segmentLen = Math.sqrt(radius * radius + radius * radius - 2 * radius * radius * Math.cos(inc));

        // Create the physics bodies
        let i = 0;
        while (i < root.bodies.length) {
            const r = i * inc;
            const x = Math.cos(r) * radius + radius;
            const y = Math.sin(r) * radius + radius;
            root.bodies[i] = physicsBody.createObject(root, {
                pos: Qt.vector2d(x, y),
                targetPos: Qt.vector2d(x, y),
                acc: Qt.vector2d(0, root.gravity)
            });
            path.pathElements.push(root.bodies[i]);
            i++;
        }

        path.startX = root.bodies[root.bodies.length - 1].pos.x;
        path.startY = root.bodies[root.bodies.length - 1].pos.y;
    }

    FrameAnimation {
        running: true
        onTriggered: () => {
            const dt = frameTime;

            let cur = root.bodies[root.bodies.length - 1];
            for (const next of root.bodies) {
                // https://en.wikipedia.org/wiki/Verlet_integration
                const newPos = cur.pos.times(2.0).minus(cur.prevPos).plus(cur.acc.times(dt * dt));
                cur.prevPos = cur.pos;
                cur.pos = newPos;

                // Move away from mouse
                const toMouse = root.mousePos.minus(cur.pos);
                const distToMouse = toMouse.length();
                if (distToMouse < 90.0) {
                    cur.pos = cur.pos.minus(toMouse.times(1.0 / distToMouse).times(0.2));
                }

                // Keep fixed distance to the next segment
                let i = 0;
                while (i < 3) {
                    const toNext = next.pos.minus(cur.pos);
                    const distToNext = toNext.length();
                    const error = root.segmentLen - distToNext;
                    if (Math.abs(error) > 4) {
                        const pull = toNext.times(1.0 / distToNext).times(error).times(0.1);
                        cur.pos = cur.pos.minus(pull);
                        next.pos = next.pos.plus(pull.times(0.5));
                    }
                    i++;
                }

                // Move toward target pos
                const toTarget = cur.targetPos.minus(cur.pos);
                cur.pos = cur.pos.plus(toTarget.times(0.01));

                cur = next;
            }

            path.startX = root.bodies[root.bodies.length - 1].pos.x;
            path.startY = root.bodies[root.bodies.length - 1].pos.y;
        }
    }
}
