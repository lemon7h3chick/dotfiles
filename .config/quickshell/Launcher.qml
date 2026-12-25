import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: launcher
    visible: false
    implicitWidth: 450
    implicitHeight: 350
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property var results: DesktopEntries.applications.values
        .filter(a => !a.noDisplay && a.name.toLowerCase().includes(search.text.toLowerCase()))
        .sort((a, b) => a.name.localeCompare(b.name))

    onVisibleChanged: if (visible) search.forceActiveFocus()

    function run(app) {
        if (!app) return
        if (app.runInTerminal) Quickshell.execDetached(["foot", ...app.command])
        else app.execute()
        visible = false
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            search.text = ""
            list.currentIndex = 0
            launcher.visible = !launcher.visible
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#1e1e2e"
        radius: 8
        border { width: 2; color: "#89b4fa" }

        TextInput {
            id: search
            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 16 }
            color: "#cdd6f4"
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 }
            focus: true
            onTextChanged: list.currentIndex = 0
            onAccepted: launcher.run(launcher.results[list.currentIndex])
            Keys.onEscapePressed: launcher.visible = false
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
        }

        ListView {
            id: list
            anchors { top: search.bottom; bottom: parent.bottom; left: parent.left; right: parent.right; margins: 10 }
            clip: true
            model: launcher.results

            delegate: Rectangle {
                required property var modelData
                required property int index
                width: list.width
                height: 32
                radius: 6
                color: ListView.isCurrentItem ? "#313244" : "transparent"

                IconImage {
                    id: appIcon
                    anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                    implicitSize: 22
                    source: Quickshell.iconPath(modelData.icon, "application-x-executable")
                }

                Text {
                    anchors { left: appIcon.right; leftMargin: 10; verticalCenter: parent.verticalCenter }
                    text: modelData.name
                    color: "#cdd6f4"
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: list.currentIndex = index
                    onClicked: launcher.run(modelData)
                }
            }
        }
    }
}
