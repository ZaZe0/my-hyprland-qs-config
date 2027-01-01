import Quickshell
import Quickshell.Io
import QtQuick
import "modules"

ShellRoot {
    ClipPanel { id: panel }

    IpcHandler {
        target: "clipboard"
        function toggle(): void { panel.toggle() }
        function show(): void { panel.open = true }
        function hide(): void { panel.open = false }
    }
}
