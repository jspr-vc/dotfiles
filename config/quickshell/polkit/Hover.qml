import QtQuick

MouseArea {
    id: root

    property color tint: Theme.m3onSurface
    property real radius
    property bool disabled

    anchors.fill: parent
    enabled: !disabled
    hoverEnabled: true
    cursorShape: disabled ? Qt.ArrowCursor : Qt.PointingHandCursor

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.tint
        opacity: root.disabled ? 0 : root.pressed ? 0.12 : root.containsMouse ? 0.08 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: 120
            }
        }
    }
}
