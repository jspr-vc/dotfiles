import QtQuick

// Plain text only: polkit messages come from other programs and must not
// render as markup inside an authentication prompt.
Text {
    color: Theme.m3onSurface
    font.family: Theme.sans
    font.pointSize: 14
    textFormat: Text.PlainText
}
