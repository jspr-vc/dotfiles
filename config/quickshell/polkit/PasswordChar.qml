import QtQuick
import M3Shapes

Item {
    id: root

    required property int index
    required property real size
    required property list<int> shapes
    required property bool error

    implicitWidth: size
    implicitHeight: size

    ListView.onRemove: {
        initAnim.stop();
        removeAnim.start();
    }

    SequentialAnimation {
        id: initAnim

        running: true

        ParallelAnimation {
            EffectsAnim {
                target: root
                property: "opacity"
                from: 0
                to: 1
            }
            SpatialAnim {
                target: root
                property: "scale"
                from: 0
                to: 1
            }
            EffectsAnim {
                target: root
                property: "implicitWidth"
                from: root.size
                to: root.size * 1.3
            }
        }
        PauseAnimation {
            duration: 180
        }
        PropertyAction {
            target: charShape
            property: "shape"
            value: MaterialShape.Circle
        }
        ParallelAnimation {
            SpatialAnim {
                target: charShape
                property: "scale"
                to: 2 / 3
            }
            EffectsAnim {
                target: root
                property: "implicitWidth"
                to: root.size
            }
        }
    }

    SequentialAnimation {
        id: removeAnim

        PropertyAction {
            target: root
            property: "ListView.delayRemove"
            value: true
        }
        ParallelAnimation {
            EffectsAnim {
                target: root
                property: "opacity"
                to: 0
            }
            EffectsAnim {
                target: root
                property: "scale"
                to: 0.5
            }
        }
        PropertyAction {
            target: root
            property: "ListView.delayRemove"
            value: false
        }
    }

    MaterialShape {
        id: charShape

        anchors.centerIn: parent
        implicitSize: root.size * 1.5
        shape: root.shapes[root.index % root.shapes.length] ?? MaterialShape.Circle
        color: root.error ? Theme.m3error : Theme.m3onSurface

        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }
    }
}
