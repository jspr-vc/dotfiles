pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string sans: "GoogleSansFlex"
    readonly property string mono: "CaskaydiaCove NF"
    readonly property string icons: "Material Symbols Rounded"

    property color m3primary: "#a6d0ca"
    property color m3onPrimary: "#0a3733"
    property color m3primaryContainer: "#254e49"
    property color m3onPrimaryContainer: "#c2ece6"
    property color m3secondaryContainer: "#324b47"
    property color m3onSecondaryContainer: "#cde8e2"
    property color m3tertiaryContainer: "#3a4a60"
    property color m3onTertiaryContainer: "#d3e4fd"
    property color m3error: "#ffb4ab"
    property color m3errorContainer: "#93000a"
    property color m3onErrorContainer: "#ffdad6"
    property color m3surfaceContainerLow: "#161d1c"
    property color m3surfaceContainerHigh: "#242b2a"
    property color m3surfaceContainerHighest: "#2f3635"
    property color m3onSurface: "#dce8e6"
    property color m3onSurfaceVariant: "#bec9c6"
    property color m3outlineVariant: "#3f4947"
    property color m3scrim: "#000000"

    // Caelestia's scheme file is the only thing shared with the shell. A
    // missing or malformed file leaves the defaults above.
    function load(data: string): void {
        try {
            const colours = JSON.parse(data).colours ?? {};
            for (const [schemeName, value] of Object.entries(colours)) {
                const name = `m3${schemeName}`;
                if (root.hasOwnProperty(name) && /^[0-9a-fA-F]{6}$/.test(value))
                    root[name] = `#${value}`;
            }
        } catch (e) {
            console.warn("polkit: could not read colour scheme:", e);
        }
    }

    FileView {
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/caelestia/scheme.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.load(text())
    }
}
