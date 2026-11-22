pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Services.Polkit
import M3Shapes

Item {
    id: root

    required property AuthFlow flow
    property bool closing

    // The flow is destroyed the moment it completes, so hold what the
    // dialog shows while it animates out
    property string message
    property string actionId
    property string userName

    signal closed

    property bool wrongPassword
    property bool detailsOpen
    property string vendor
    property string command
    property string runAs
    readonly property bool checking: !!flow && !flow.isResponseRequired && !flow.isCompleted
    readonly property bool canSubmit: !!flow?.isResponseRequired && !!password.text
    readonly property int identityCount: flow?.identities.length ?? 0

    function submit(): void {
        if (!canSubmit)
            return;
        wrongPassword = false;
        flow.submit(password.text);
        password.clear();
    }

    function loadFlowDetails(): void {
        if (!flow)
            return;
        wrongPassword = false;
        detailsOpen = false;
        vendor = "";
        command = "";
        runAs = "";
        actionInfo.exec(["pkaction", "--action-id", flow.actionId, "--verbose"]);
        if (flow.actionId === "org.freedesktop.policykit.exec")
            pkexecArgs.running = true;
    }

    onFlowChanged: loadFlowDetails()

    implicitWidth: 500
    implicitHeight: card.implicitHeight

    readonly property real targetHeight: content.implicitHeight + content.anchors.topMargin + 32

    scale: 0.95
    opacity: 0
    Component.onCompleted: {
        loadFlowDetails();
        scale = Qt.binding(() => closing ? 0.95 : 1);
        opacity = Qt.binding(() => closing ? 0 : 1);
    }

    Behavior on scale {
        NumberAnimation {
            duration: root.closing ? 150 : 200
            easing.type: Easing.OutCubic
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: root.closing ? 150 : 200
        }
    }

    onOpacityChanged: {
        if (closing && opacity < 0.05)
            closed();
    }

    Binding {
        when: !!root.flow
        root.message: root.flow?.message ?? ""
        root.actionId: root.flow?.actionId ?? ""
        root.userName: root.flow?.selectedIdentity?.displayName ?? ""
        restoreMode: Binding.RestoreNone
    }

    Process {
        id: actionInfo

        stdout: StdioCollector {
            onStreamFinished: root.vendor = text.match(/^\s*vendor:\s*(.+)$/m)?.[1].trim() ?? ""
        }
    }

    // pkexec is still waiting on us, so the newest one is the requester
    Process {
        id: pkexecArgs

        command: ["ps", "-C", "pkexec", "-o", "args=", "--sort=-start_time"]
        stdout: StdioCollector {
            onStreamFinished: {
                const args = text.split("\n")[0].trim().split(/\s+/).slice(1);
                let user = "root";
                while (args[0]?.startsWith("--")) {
                    const opt = args.shift();
                    if (opt === "--user")
                        user = args.shift() ?? user;
                }
                root.command = args.join(" ");
                root.runAs = root.command ? user : "";
            }
        }
    }

    Connections {
        function onAuthenticationFailed(): void {
            root.wrongPassword = true;
            password.shake();
        }

        function onIsResponseRequiredChanged(): void {
            if (root.flow.isResponseRequired)
                password.takeFocus();
        }

        target: root.flow
    }

    Rectangle {
        id: card

        anchors.left: parent.left
        anchors.right: parent.right
        implicitHeight: root.targetHeight
        clip: true
        radius: 36
        color: Theme.m3surfaceContainerHigh

        ColumnLayout {
            id: content

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.topMargin: 40
            anchors.leftMargin: 32
            anchors.rightMargin: 32
            spacing: 28

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 18

                Item {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: 72
                    implicitHeight: 72

                    MaterialShape {
                        id: badge

                        anchors.centerIn: parent
                        implicitSize: 72
                        shape: MaterialShape.Cookie9Sided
                        color: root.wrongPassword ? Theme.m3errorContainer : Theme.m3primaryContainer

                        Behavior on color {
                            ColorAnimation {
                                duration: 150
                            }
                        }

                        RotationAnimation on rotation {
                            running: root.checking
                            loops: Animation.Infinite
                            from: badge.rotation
                            to: badge.rotation + 360
                            duration: 1800
                        }
                    }

                    Icon {
                        anchors.centerIn: parent
                        text: "lock"
                        color: root.wrongPassword ? Theme.m3onErrorContainer : Theme.m3onPrimaryContainer
                        fill: 1
                        font.pointSize: 24
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "Authentication required"
                    font.pointSize: 24
                    font.weight: 640
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }

                Label {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.maximumWidth: 380
                    text: root.message
                    color: Theme.m3onSurfaceVariant
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 52
                radius: height / 2
                color: Theme.m3surfaceContainerLow

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 20
                    spacing: 12

                    Icon {
                        text: "terminal"
                        color: Theme.m3primary
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.command || root.actionId
                        font.family: Theme.mono
                        font.pointSize: 12
                        elide: Text.ElideMiddle
                    }

                    Label {
                        visible: !!root.runAs
                        text: `as ${root.runAs}`
                        color: Theme.m3onSurfaceVariant
                        font.pointSize: 12
                        font.weight: Font.Medium
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 12

                PasswordField {
                    id: password

                    Layout.fillWidth: true
                    label: {
                        const prompt = (root.flow?.inputPrompt ?? "").replace(/:\s*$/, "");
                        if (prompt && prompt.toLowerCase() !== "password")
                            return prompt;
                        return `Password for ${root.userName}`;
                    }
                    error: root.wrongPassword
                    busy: root.checking
                    echo: !!root.flow?.responseVisible

                    Component.onCompleted: takeFocus()
                    onTextChanged: {
                        if (text)
                            root.wrongPassword = false;
                    }
                    onAccepted: root.submit()
                    onCancelled: root.flow?.cancelAuthenticationRequest()
                }

                Label {
                    Layout.fillWidth: true
                    Layout.leftMargin: 16
                    Layout.rightMargin: 16
                    visible: text.length > 0
                    text: root.checking ? "Checking password…" : root.wrongPassword ? "That password didn’t work. Try again." : root.flow?.supplementaryMessage ?? ""
                    color: !root.checking && (root.wrongPassword || root.flow?.supplementaryIsError) ? Theme.m3error : Theme.m3onSurfaceVariant
                    font.pointSize: 12
                    font.weight: Font.Medium
                    wrapMode: Text.WordWrap
                }

                Rectangle {
                    implicitWidth: toggleRow.implicitWidth + 26
                    implicitHeight: 36
                    radius: height / 2
                    visible: !root.checking
                    color: root.detailsOpen ? Theme.m3secondaryContainer : "transparent"

                    RowLayout {
                        id: toggleRow

                        anchors.centerIn: parent
                        spacing: 6

                        Label {
                            text: "Details"
                            color: root.detailsOpen ? Theme.m3onSecondaryContainer : Theme.m3primary
                            font.weight: Font.Medium
                        }

                        Icon {
                            text: "expand_more"
                            rotation: root.detailsOpen ? 180 : 0
                            color: root.detailsOpen ? Theme.m3onSecondaryContainer : Theme.m3primary

                            Behavior on rotation {
                                NumberAnimation {
                                    duration: 150
                                }
                            }
                        }
                    }

                    Hover {
                        radius: parent.radius
                        onClicked: root.detailsOpen = !root.detailsOpen
                    }
                }

                ColumnLayout {
                    id: details

                    readonly property var rows: [
                        {
                            label: "Action",
                            value: root.actionId,
                            mono: true
                        },
                        {
                            label: "Program",
                            value: root.command,
                            mono: true
                        },
                        {
                            label: "Run as",
                            value: root.runAs,
                            mono: true
                        },
                        {
                            label: "Vendor",
                            value: root.vendor,
                            mono: false
                        }
                    ].filter(r => r.value)

                    Layout.fillWidth: true
                    visible: root.detailsOpen && !root.checking
                    spacing: 3

                    Repeater {
                        model: details.rows

                        Rectangle {
                            id: row

                            required property var modelData
                            required property int index

                            Layout.fillWidth: true
                            implicitHeight: rowContent.implicitHeight + 28
                            topLeftRadius: index === 0 ? 20 : 6
                            topRightRadius: index === 0 ? 20 : 6
                            bottomLeftRadius: index === details.rows.length - 1 ? 20 : 6
                            bottomRightRadius: index === details.rows.length - 1 ? 20 : 6
                            color: Theme.m3surfaceContainerHighest

                            ColumnLayout {
                                id: rowContent

                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.leftMargin: 20
                                anchors.rightMargin: 20
                                spacing: 4

                                Label {
                                    text: row.modelData.label
                                    color: Theme.m3onSurfaceVariant
                                    font.pointSize: 12
                                    font.weight: Font.Medium
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: row.modelData.value
                                    font.family: row.modelData.mono ? Theme.mono : Theme.sans
                                    font.pointSize: row.modelData.mono ? 12 : 14
                                    wrapMode: Text.WrapAnywhere
                                }
                            }
                        }
                    }
                }

                Label {
                    Layout.topMargin: 12
                    Layout.leftMargin: 4
                    visible: identities.visible
                    text: "Authenticate as"
                    color: Theme.m3onSurfaceVariant
                    font.weight: Font.Medium
                }

                ColumnLayout {
                    id: identities

                    Layout.fillWidth: true
                    visible: root.detailsOpen && !root.checking && root.identityCount > 1
                    spacing: 3

                    Repeater {
                        model: root.flow?.identities ?? []

                        Rectangle {
                            id: identity

                            required property var modelData
                            required property int index
                            readonly property bool selected: root.flow?.selectedIdentity === modelData

                            Layout.fillWidth: true
                            implicitHeight: 72
                            topLeftRadius: index === 0 ? 24 : 6
                            topRightRadius: index === 0 ? 24 : 6
                            bottomLeftRadius: index === root.identityCount - 1 ? 24 : 6
                            bottomRightRadius: index === root.identityCount - 1 ? 24 : 6
                            color: selected ? Theme.m3secondaryContainer : Theme.m3surfaceContainerHighest

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 16
                                anchors.rightMargin: 20
                                spacing: 16

                                Rectangle {
                                    implicitWidth: 40
                                    implicitHeight: 40
                                    radius: identity.selected ? 20 : 12
                                    color: identity.selected ? Theme.m3primaryContainer : Theme.m3tertiaryContainer

                                    Label {
                                        anchors.centerIn: parent
                                        text: identity.modelData.displayName.charAt(0).toUpperCase()
                                        color: identity.selected ? Theme.m3onPrimaryContainer : Theme.m3onTertiaryContainer
                                        font.pointSize: 16
                                        font.weight: Font.Medium
                                    }
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: identity.modelData.isGroup ? `${identity.modelData.displayName} (group)` : identity.modelData.displayName
                                    color: identity.selected ? Theme.m3onSecondaryContainer : Theme.m3onSurface
                                    font.weight: Font.Medium
                                    elide: Text.ElideRight
                                }

                                Icon {
                                    text: identity.selected ? "radio_button_checked" : "radio_button_unchecked"
                                    color: Theme.m3primary
                                }
                            }

                            Hover {
                                radius: 12
                                onClicked: {
                                    root.flow.selectedIdentity = identity.modelData;
                                    password.takeFocus();
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                id: buttons

                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 12

                DialogButton {
                    Layout.preferredWidth: (buttons.width - buttons.spacing) * 0.4
                    text: "Cancel"
                    bg: Theme.m3secondaryContainer
                    fg: Theme.m3onSecondaryContainer
                    radius: height / 2
                    onClicked: root.flow?.cancelAuthenticationRequest()
                }

                DialogButton {
                    Layout.fillWidth: true
                    text: root.checking ? "Checking" : root.wrongPassword ? "Try again" : "Authenticate"
                    bg: Theme.m3primary
                    fg: Theme.m3onPrimary
                    radius: root.checking ? height / 2 : 16
                    disabled: !root.canSubmit
                    onClicked: root.submit()
                }
            }
        }
    }

    component DialogButton: Rectangle {
        id: button

        property string text
        property color bg
        property color fg
        property bool disabled

        signal clicked

        implicitHeight: 56
        color: disabled ? Qt.alpha(Theme.m3onSurface, 0.1) : bg

        Behavior on radius {
            NumberAnimation {
                duration: 150
            }
        }

        Label {
            anchors.centerIn: parent
            text: button.text
            color: button.disabled ? Qt.alpha(Theme.m3onSurface, 0.38) : button.fg
            font.weight: Font.Medium
        }

        Hover {
            radius: button.radius
            disabled: button.disabled
            tint: button.fg
            onClicked: button.clicked()
        }
    }
}
