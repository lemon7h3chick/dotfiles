import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: menu
    visible: false
    implicitWidth: 240
    implicitHeight: 220
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    readonly property var actions: [
        { name: "\uf023  Lock",      cmd: ["loginctl", "lock-session"] },
        { name: "\uf186  Sleep",     cmd: ["systemctl", "suspend"] },
        { name: "\uf08b  Log out",   cmd: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { name: "\uf021  Restart",   cmd: ["systemctl", "reboot"] },
        { name: "\uf011  Shut down", cmd: ["systemctl", "poweroff"] }
    ]

    function run(i) {
        visible = false
        Quickshell.execDetached(actions[i].cmd)
    }

    onVisibleChanged: if (visible) list.forceActiveFocus()

    IpcHandler {
        target: "power"
        function toggle(): void {
            list.currentIndex = 0
            menu.visible = !menu.visible
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#1e1e2e"
        radius: 10
        border { width: 2; color: "#89b4fa" }

        ListView {
            id: list
            anchors { fill: parent; margins: 10 }
            focus: true
            model: menu.actions
            Keys.onReturnPressed: menu.run(currentIndex)
            Keys.onEscapePressed: menu.visible = false

            delegate: Rectangle {
                required property var modelData
                required property int index
                width: list.width
                height: 40
                radius: 6
                color: ListView.isCurrentItem ? "#313244" : "transparent"

                Text {
                    anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                    text: modelData.name
                    color: "#cdd6f4"
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 15 }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: list.currentIndex = index
                    onClicked: menu.run(index)
                }
            }
        }
    }
}
