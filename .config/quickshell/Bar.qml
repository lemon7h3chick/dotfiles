import Quickshell
import QtQuick
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Bluetooth
import Quickshell.Wayland

Variants {
    model: Quickshell.screens
    
    PanelWindow {
        id: panel
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: 30
        color: "#1e1e2e"

        // Workspaces
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Repeater {
                model: 10

                Rectangle {
                    id: ws
                    required property int index
                    readonly property int wsId: index + 1
                    readonly property bool active: Hyprland.focusedWorkspace?.id === wsId
                    readonly property bool used: Hyprland.workspaces.values.some(w => w.id === wsId && w.toplevels.values.length > 0)

                    width: 24
                    height: 22
                    radius: 6
                    visible: wsId <= 5 || used || active
                    color: active ? "#89b4fa" : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: ws.wsId
                        color: ws.active ? "#1e1e2e" : ws.used ? "#cdd6f4" : "#585b70"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 13
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${ws.wsId} })`)
                    }
                }
            }
        }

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
            
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: calendar.toggle(parent)
            }
        }

        Calendar {
            id: calendar
            bar: panel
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
                const get = key => Number(data.match(new RegExp("^" + key + ":\\s+(\\d+)", "m"))?.[1] ?? 0)
                const total = get("MemTotal")
                const used = total - get("MemFree") - get("Buffers")
                             - get("Cached") - get("SReclaimable") + get("Shmem")
                return { total: total, used: used }
            }
            readonly property int used: mem.total ? Math.round(mem.used / mem.total * 100) : 0

            
            text: String.fromCodePoint(0xF035B) + " " + used + "%  "
                  + (mem.used / 1048576).toFixed(1) + "/"
                  + (mem.total / 1048576).toFixed(1) + " GB"
            color: "#cdd6f6"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 14

        }
        
        // Lets Quickshell read the speaker's volume
        PwObjectTracker {
            objects: [ Pipewire.defaultAudioSink ]
        }

	IdleInhibitor {
            window: panel
            enabled: coffee.awake
        }

        // Volume and battery
        Row {
            id: rightSide
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 16

            property string ssid: ""

            Process {
                id: wifi
                command: ["sh", "-c", 'd=$(ls /sys/class/net | grep ^wl | head -n1); iw dev "$d" link | sed -n "s/^[[:space:]]*SSID: //p"']
                running: true
                stdout: StdioCollector {
                    onStreamFinished: rightSide.ssid = text.trim()
                }
            }

            Timer {
                interval: 5000
                running: true
                repeat: true
                onTriggered: wifi.running = true
            }

	    // Stay awake
            Text {
                id: coffee
                property bool awake: false

                text: String.fromCodePoint(awake ? 0xF0176 : 0xF06CA)
                color: awake ? "#f38ba8" : "#585b70"
		
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 16

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: coffee.awake = !coffee.awake
                }
            }  

            Text {
                readonly property var audio: Pipewire.defaultAudioSink?.audio
                readonly property int vol: audio ? Math.round(audio.volume * 100) : 0

                text: !audio ? ""
                      : audio.muted ? "\ueee8  muted"
                      : (vol === 0 ? "\uf026 " : vol < 50 ? "\uf027 " : "\uf028  ")
                        + vol + "%"
                color: "#cdd6f6"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 14

                MouseArea {
                    anchors.fill: parent
                    onClicked: if (parent.audio) parent.audio.muted = !parent.audio.muted
                    onWheel: wheel => {
                        if (!parent.audio) return
                        const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05
                        parent.audio.volume = Math.max(0, Math.min(1, parent.audio.volume + step))
                    }
                }
            }

            // Bluetooth: left-click to manage, right-click on/off
            Text {
                readonly property var adapter: Bluetooth.defaultAdapter
                readonly property var connected: Bluetooth.devices.values.filter(d => d.connected)

                visible: adapter !== null
                text: !adapter?.enabled ? String.fromCodePoint(0xF00B2)
                      : connected.length ? String.fromCodePoint(0xF00B1) + " " + connected[0].name
                      : String.fromCodePoint(0xF00AF)
                textFormat: Text.PlainText
                color: "#cdd6f6"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 14

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton && parent.adapter)
                            parent.adapter.enabled = !parent.adapter.enabled
                        else
                            Quickshell.execDetached(["foot", "bluetui"])
                    }
                }
            }

            // Wi-Fi: click to manage
            Text {
                text: rightSide.ssid ? String.fromCodePoint(0xF05A9) + " " + rightSide.ssid
                             : String.fromCodePoint(0xF05AA)
                textFormat: Text.PlainText
                color: "#cdd6f6"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 14

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached(["foot", "sh", "-c",
                        "if systemctl is-active -q NetworkManager; then nmtui; else impala; fi"])
                }
            }

            Text {
                readonly property var battery: UPower.displayDevice
                readonly property int pct: Math.round(battery.percentage * 100)
                readonly property bool charging: battery.state === UPowerDeviceState.Charging

                readonly property var chargingIcons: [0xF089F, 0xF089C, 0xF0086, 0xF0087, 0xF0088,
                                                      0xF089D, 0xF0089, 0xF089E, 0xF008A, 0xF008B, 0xF0085]
                readonly property var normalIcons: [0xF008E, 0xF007A, 0xF007B, 0xF007C, 0xF007D,
                                                    0xF007E, 0xF007F, 0xF0080, 0xF0081, 0xF0082, 0xF0079]

                readonly property int step: Math.max(0, Math.min(10, Math.floor(pct / 10)))

                visible: battery.isLaptopBattery
                text: String.fromCodePoint(charging ? chargingIcons[step] : normalIcons[step])
                      + " " + pct + "%"
                color: "#cdd6f6"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 14
            }
        }
    }
}
