import Quickshell.Io
import QtQuick

Item {
    id: link

    required property string dir
    property string screenName: ""
    property string draft: ""
    property var geo: null
    property bool failed: false
    property bool dirty: false
    property bool stopped: false

    function send() {
        if (stopped || !dir || !draft)
            return;
        if (proc.running) {
            dirty = true;
            return;
        }
        dirty = false;
        proc.command = ["qs", "-p", dir + "/shell.qml", "ipc", "call", "deskedit", "preview", screenName, draft];
        proc.running = true;
    }
    onDraftChanged: send()

    Process {
        id: proc
        stdout: StdioCollector {
            onStreamFinished: {
                if (link.stopped)
                    return;
                try {
                    link.geo = JSON.parse(text);
                    link.failed = false;
                } catch (e) {
                    link.failed = true;
                }
            }
        }
        onExited: if (link.dirty)
            Qt.callLater(link.send)
    }
    // stop talking and the wallpaper leaves the edit mode by itself
    Timer {
        interval: 1000
        repeat: true
        running: !link.stopped
        triggeredOnStart: true
        onTriggered: link.send()
    }
}
