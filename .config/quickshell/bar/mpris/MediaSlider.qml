import QtQuick
import QtQuick.Templates as T
import QtQuick.Effects

T.Slider {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset, implicitHandleWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset, implicitHandleHeight + topPadding + bottomPadding)

    background: Rectangle {
        x: control.leftPadding
        y: control.topPadding + control.availableHeight / 2 - height / 2
        implicitWidth: 200
        implicitHeight: 7
        width: control.availableWidth
        height: implicitHeight

        color: "#59622D"
        border.width: 0

        Rectangle {
            id: fill

            anchors {
                top: parent.top
                bottom: parent.bottom
            }

            width: control.handle.x + (control.handle.width / 2) - parent.x
            radius: parent.radius
            color: "#C0DB4C"
        }
        MultiEffect {
            source: fill
            anchors.fill: fill
            blur: 1.0
            brightness: 0.3
            blurEnabled: true
            Behavior on opacity {
                NumberAnimation {
                    duration: 100
                }
            }
        }
    }

    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + control.availableHeight / 2 - height / 2
        implicitWidth: 16
        implicitHeight: 16
        rotation: 45
        color: "#E3FE6F"
    }
}
