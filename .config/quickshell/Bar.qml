import Quickshell
import QtQuick
import Quickshell.Hyprland
import Quickshell.Io

Variants {
    model: Quickshell.screens
    
    PanelWindow {
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: 30
        color: "#1e1e2e"

        // Clock
        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        Text {
            id: time
            anchors.centerIn: parent
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: "#f9e2af"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 14
            font.bold: true
        }

        // Date
        Text {
            anchors.right: time.left
            anchors.rightMargin: 75
            anchors.verticalCenter: time.verticalCenter
            text: Qt.formatDateTime(clock.date, "dddd, MMM d")
            color: "#cdd6f6"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 14
        }

        FileView {
            id: meminfo
            path: "/proc/meminfo"
        }

        Timer {
            interval: 3000
            running: true
            repeat: true
            onTriggered: meminfo.reload()
        }

        // RAM usage
        Text {
            anchors.left: time.right
            anchors.leftMargin: 75
            anchors.verticalCenter: time.verticalCenter

             readonly property var mem: {
                    const data = meminfo.text()
                    const total = Number(data.match(/MemTotal:\s+(\d+)/)?.[1] ?? 0)
                    const free = Number(data.match(/MemAvailable:\s+(\d+)/)?.[1] ?? 0)
                    return { total: total, used: total - free }
            }
            readonly property int used: mem.total ? Math.round(mem.used / mem.total * 100) : 0

            
            text: String.fromCodePoint(0xF035B) + " " + used + "%  "
                  + (mem.used / 1048576).toFixed(1) + "/"
                  + (mem.total / 1048576).toFixed(1) + " GB"
            color: "#cdd6f6"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 14

        }
    }
}
