import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: clip
    visible: false
    implicitWidth: 520
    implicitHeight: 400
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property var items: []
    readonly property var results: items.filter(l => l.toLowerCase().includes(search.text.toLowerCase()))

    onVisibleChanged: if (visible) search.forceActiveFocus()

    Process {
        id: loader
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: clip.items = text.split("\n").filter(l => l !== "")
        }
    }

    // Sends one history line to a cliphist command
    function send(script, line) {
        Quickshell.execDetached(["sh", "-c", script, "sh", line])
    }

    function pick(line) {
        if (!line) return
        send('printf "%s\\n" "$1" | cliphist decode | wl-copy', line)
        visible = false
    }

    function remove(line) {
        if (!line) return
        send('printf "%s\\n" "$1" | cliphist delete', line)
        items = items.filter(l => l !== line)
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void {
            if (!clip.visible) {
                search.text = ""
                loader.running = true
            }
            clip.visible = !clip.visible
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#1e1e2e"
        radius: 10
        border { width: 2; color: "#89b4fa" }

        TextInput {
            id: search
            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 16 }
            color: "#cdd6f4"
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 }
            onAccepted: clip.pick(clip.results[list.currentIndex])
            Keys.onEscapePressed: clip.visible = false
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDeletePressed: clip.remove(clip.results[list.currentIndex])
        }

        ListView {
            id: list
            anchors { top: search.bottom; bottom: parent.bottom; left: parent.left; right: parent.right; margins: 10 }
            clip: true
            model: clip.results

            delegate: Rectangle {
                required property string modelData
                required property int index
                width: list.width
                height: 32
                radius: 6
                color: ListView.isCurrentItem ? "#313244" : "transparent"
                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                    verticalAlignment: Text.AlignVCenter
                    text: modelData.slice(modelData.indexOf("\t") + 1)
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: "#cdd6f4"
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 13 }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: list.currentIndex = index
                    onClicked: clip.pick(modelData)
                }
            }
        }
    }
}
