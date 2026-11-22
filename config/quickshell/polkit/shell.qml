//@ pragma UseQApplication
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Polkit
import Quickshell.Wayland

ShellRoot {
    id: root

    readonly property bool open: agent.isActive && !!agent.flow
    property bool closing

    // Keeps the surfaces alive until the dialog has faded out
    onOpenChanged: closing = !open

    PolkitAgent {
        id: agent
    }

    // bin/polkit-agent polls this to decide whether to fall back
    IpcHandler {
        target: "polkit"

        function status(): string {
            return agent.isRegistered ? "registered" : "unregistered";
        }
    }

    LazyLoader {
        active: root.open || root.closing

        Scope {
            id: prompt

            readonly property ShellScreen screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]

            // The backdrop lives on its own surface so screen-share protection,
            // which blanks whole surfaces, only hides the dialog
            PanelWindow {
                screen: prompt.screen
                color: "transparent"
                WlrLayershell.namespace: "polkit-agent-scrim"
                WlrLayershell.exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Top
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

                anchors.top: true
                anchors.bottom: true
                anchors.left: true
                anchors.right: true

                Rectangle {
                    anchors.fill: parent
                    color: Qt.alpha(Theme.m3scrim, 0.5)
                    opacity: 0
                    Component.onCompleted: opacity = Qt.binding(() => root.closing ? 0 : 1)

                    Behavior on opacity {
                        NumberAnimation {
                            duration: root.closing ? 150 : 200
                        }
                    }
                }
            }

            PanelWindow {
                readonly property int shadowMargin: 48

                screen: prompt.screen
                color: "transparent"
                WlrLayershell.namespace: "polkit-agent"
                WlrLayershell.exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

                anchors.top: true
                margins.top: Math.max(0, (prompt.screen.height - dialog.targetHeight) / 2 - shadowMargin)

                implicitWidth: dialog.implicitWidth + shadowMargin * 2
                implicitHeight: dialog.targetHeight + shadowMargin * 2

                AuthDialog {
                    id: dialog

                    anchors.top: parent.top
                    anchors.topMargin: parent.shadowMargin
                    anchors.horizontalCenter: parent.horizontalCenter
                    flow: agent.flow
                    closing: root.closing
                    onClosed: root.closing = false
                }
            }
        }
    }
}
