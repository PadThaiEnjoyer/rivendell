import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Effects
import QtQuick.Particles
import "./"

PanelWindow {
    property var modelData
    screen: modelData

    aboveWindows: false
    color: "transparent"
    anchors {
        top: true
        left: true
        bottom: true
        right: true
    }

    Image {
        id: bg
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        source: `${Globals.assetsdir}/${Globals.isDarkTheme ? "darkbg" : "bg"}.png`
        smooth: false
    }
    MultiEffect {
        source: bg
        anchors.fill: bg
        blurEnabled: false
        blurMax: 24
        blur: 1.0
    }

    Text {
        id: timetxt
        x: 900
        y: 150
        font.family: "BigBlueTermPlusNerdFont"
        font.pointSize: 100
        font.bold: true
        color: Globals.isDarkTheme ? "#9292B6" : "#3B2640"

        Process {
            id: dateProc
            command: ["date", "+%H %M"]
            running: true
            stdout: SplitParser {
                onRead: data => timetxt.text = data
            }
        }
        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: dateProc.running = true
        }
    }

    // ParticleSystem {
    //     x: 1030
    //     y: 680
    //     width: 200
    //     ImageParticle {
    //         groups: ["water"]
    //         //sprites: Sprite {
    //         //	source: "leaf1.png"
    //         //	//frameCount: 6
    //         //	//frameDuration: 80
    //         //}
    //         spritesInterpolate: false
    //
    //         rotationVariation: 360
    //         rotationVelocityVariation: 360
    //     }
    //     ImageParticle {
    //         groups: ["trail"]
    //         source: "qrc:///particleresources/glowdot.png"
    //         color: "#7765A5E7"
    //         z: -2
    //     }
    //     Emitter {
    //         anchors.bottom: parent.top
    //         anchors.left: parent.left
    //         anchors.right: parent.right
    //
    //         group: "water"
    //         emitRate: 10
    //         lifeSpan: 5000
    //         lifeSpanVariation: 100
    //
    //         size: 50
    //         endSize: 40
    //         sizeVariation: 30
    //
    //         velocity: AngleDirection {
    //             angleVariation: 10
    //             magnitude: -10
    //             magnitudeVariation: 10
    //         }
    //     }
    //     TrailEmitter {
    //         follow: "water"
    //         group: "trail"
    //         emitRatePerParticle: 20
    //
    //         size: 36
    //         sizeVariation: 8
    //         endSize: 16
    //
    //         //velocity: AngleDirection {
    //         //	angleVariation: 360
    //         //	magnitude: 20
    //         //	magnitudeVariation: 10
    //         //}
    //     }
    //     Gravity {
    //         groups: ["water"]
    //         magnitude: 50
    //     }
    //     Turbulence {
    //         groups: ["trail"]
    //         strength: 8
    //     }
    // }

    //Image {
    //    id: mid
    //    scale: 1.1
    //    anchors.top: parent.top
    //    anchors.bottom: parent.bottom
    //    source: "rivendell-mid.png"
    //}

    //Image {
    //    id: fg
    //    scale: 1.1
    //    anchors.top: parent.top
    //    anchors.bottom: parent.bottom
    //    source: "rivendell-fg.png"

    //    Water {}
    //    Leaves {}
    //}
    //MultiEffect {
    //    source: fg
    //    anchors.fill: fg
    //    blurEnabled: true
    //    blurMax: 16
    //    blur: 1.0
    //}

    //MouseArea {
    //    id: mousea
    //    anchors.fill: parent
    //    enabled: true
    //    hoverEnabled: true

    //    property var midx: 0
    //    property var fgx: 0
    //    onPositionChanged: e => {
    //        var x = (e.x / parent.width - 0.5) * 2;
    //        midx = x * 2;
    //        fgx = x * 8;
    //    }
    //    Timer {
    //        id: tick
    //        interval: 10
    //        running: true
    //        repeat: true
    //        onTriggered: () => {
    //            var speed = 5;
    //            var t = 0.01 * speed;
    //            mid.x = (1 - t) * mid.x + t * parent.midx;
    //            fg.x = (1 - t) * fg.x + t * parent.fgx;
    //        }
    //    }

    //    onEntered: () => {
    //        tick.running = true;
    //    }
    //    onExited: () => {
    //        tick.running = false;
    //        tozero.running = true;
    //    }
    //    PropertyAnimation {
    //        id: tozero
    //        targets: [fg, mid]
    //        property: "x"
    //        to: 0
    //        duration: 400
    //    }
    //}
}
