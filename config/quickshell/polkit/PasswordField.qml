pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import M3Shapes

Rectangle {
    id: root

    property string label
    property bool error
    property bool busy
    property bool echo
    property bool revealed
    readonly property alias text: input.text
    readonly property list<int> shapeQueue: {
        const shapes = [MaterialShape.Slanted, MaterialShape.Arch, MaterialShape.Fan, MaterialShape.Arrow, MaterialShape.SemiCircle, MaterialShape.Triangle, MaterialShape.Diamond, MaterialShape.ClamShell, MaterialShape.Pentagon, MaterialShape.Gem, MaterialShape.Sunny, MaterialShape.VerySunny, MaterialShape.Cookie4Sided, MaterialShape.Ghostish, MaterialShape.SoftBurst];
        for (let i = shapes.length - 1; i > 0; i--) {
            const j = Math.floor(Math.random() * (i + 1));
            [shapes[i], shapes[j]] = [shapes[j], shapes[i]];
        }
        return shapes;
    }

    signal accepted
    signal cancelled

    function clear(): void {
        input.clear();
        revealed = false;
    }

    function takeFocus(): void {
        input.forceActiveFocus();
    }

    function shake(): void {
        shakeAnim.restart();
    }

    implicitHeight: 72
    radius: 20
    color: Theme.m3surfaceContainerHighest
    border.width: 2
    border.color: error ? Theme.m3error : busy ? "transparent" : input.activeFocus ? Theme.m3primary : Theme.m3outlineVariant
    opacity: busy ? 0.62 : 1

    transform: Translate {
        id: shift
    }

    Behavior on border.color {
        ColorAnimation {
            duration: 150
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: 150
        }
    }

    SequentialAnimation {
        id: shakeAnim

        ShakeStep {
            to: -10
        }
        ShakeStep {
            to: 9
        }
        ShakeStep {
            to: -7
        }
        ShakeStep {
            to: 5
        }
        ShakeStep {
            to: -3
        }
        ShakeStep {
            to: 0
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.IBeamCursor
        onClicked: input.forceActiveFocus()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 12
        spacing: 16

        Icon {
            text: "key"
            color: root.error ? Theme.m3error : Theme.m3onSurfaceVariant
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Label {
                Layout.fillWidth: true
                text: root.label
                color: root.error ? Theme.m3error : input.activeFocus && !root.busy ? Theme.m3primary : Theme.m3onSurfaceVariant
                font.pointSize: 12
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Item {
                Layout.fillWidth: true
                implicitHeight: 22
                clip: true

                TextInput {
                    id: input

                    anchors.fill: parent
                    opacity: root.echo || root.revealed ? 1 : 0
                    color: Theme.m3onSurface
                    selectionColor: Theme.m3primary
                    selectedTextColor: Theme.m3onPrimary
                    font.family: Theme.sans
                    font.pointSize: 16
                    verticalAlignment: TextInput.AlignVCenter
                    focus: true
                    enabled: !root.busy
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                    onAccepted: root.accepted()
                    Keys.onEscapePressed: root.cancelled()
                }

                ListView {
                    id: charList

                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: Math.min(4, parent.width - implicitWidth - 4)

                    implicitWidth: contentWidth
                    implicitHeight: 14

                    orientation: Qt.Horizontal
                    spacing: 4
                    interactive: false
                    // Opacity rather than visible, so delegates keep their
                    // settled disc state across a reveal.
                    opacity: root.echo || root.revealed ? 0 : 1

                    model: ScriptModel {
                        values: input.text.split("")
                    }

                    delegate: PasswordChar {
                        size: charList.implicitHeight
                        shapes: root.shapeQueue
                        error: root.error
                    }
                }
            }
        }

        Item {
            implicitWidth: 44
            implicitHeight: 44

            Icon {
                anchors.centerIn: parent
                text: root.error ? "error" : root.revealed ? "visibility_off" : "visibility"
                color: root.error ? Theme.m3error : Theme.m3onSurfaceVariant
            }

            Hover {
                radius: 22
                disabled: root.error || root.echo || !input.text
                onClicked: root.revealed = !root.revealed
            }
        }
    }

    component ShakeStep: NumberAnimation {
        target: shift
        property: "x"
        duration: 70
        easing.type: Easing.OutQuad
    }
}
