import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import QtQuick

PanelWindow {
    id: osd
    visible: false
    anchors.bottom: true
    margins.bottom: 80
    implicitWidth: 280
    implicitHeight: 48
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay

    property string kind: "volume"
    property int brightness: 0
    readonly property var audio: Pipewire.defaultAudioSink?.audio
    readonly property int vol: audio ? Math.round(audio.volume * 100) : 0
    readonly property int value: kind === "volume" ? vol : brightness
    readonly property string icon: kind !== "volume" ? "\uf185"
        : audio?.muted ? "\ueee8" : vol === 0 ? "\uf026" : vol < 50 ? "\uf027" : "\uf028"

    PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }

    function show(k) {
        kind = k
        visible = true
        hideTimer.restart()
    }

    Timer { id: hideTimer; interval: 1500; onTriggered: osd.visible = false }

    Process {
        id: reader
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                osd.brightness = parseInt(text.split(",")[3])
                osd.show("brightness")
            }
        }
    }

    IpcHandler {
        target: "osd"
        function volume(): void { osd.show("volume") }
        function light(): void { reader.running = true }
    }

    Rectangle {
        anchors.fill: parent
        color: "#1e1e2e"
        radius: 10
        border { width: 2; color: "#89b4fa" }

        Text {
            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
            text: osd.icon
            color: "#cdd6f4"
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 18 }
        }

        Rectangle {
            anchors { left: parent.left; leftMargin: 52; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            height: 8
            radius: 4
            color: "#313244"

            Rectangle {
                width: parent.width * Math.min(osd.value, 100) / 100
                height: parent.height
                radius: 4
                color: "#89b4fa"
                Behavior on width { NumberAnimation { duration: 120 } }
            }
        }
    }
}
