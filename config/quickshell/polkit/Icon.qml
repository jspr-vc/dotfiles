import QtQuick

Text {
    property real fill

    color: Theme.m3onSurface
    font.family: Theme.icons
    font.pointSize: 18
    font.variableAxes: ({
            FILL: fill
        })
    textFormat: Text.PlainText
}
