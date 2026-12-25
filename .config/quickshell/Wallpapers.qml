import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Qt.labs.folderlistmodel
import QtQuick

PanelWindow {
    id: picker
    visible: false
    implicitWidth: 660
    implicitHeight: 420
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    onVisibleChanged: if (visible) grid.forceActiveFocus()

    function apply(path) {
        if (!path) return
        Quickshell.execDetached(["awww", "img", "--transition-type", "grow", path])
        visible = false
    }

    IpcHandler {
        target: "wallpaper"
        function toggle(): void { picker.visible = !picker.visible }
    }

    FolderListModel {
        id: files
        folder: "file://" + Quickshell.env("HOME") + "/Pictures/Wallpapers"
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
        showDirs: false
    }

    Rectangle {
        anchors.fill: parent
        color: "#1e1e2e"
        radius: 10
        border { width: 2; color: "#89b4fa" }

        GridView {
            id: grid
            anchors { fill: parent; margins: 10 }
            clip: true
            focus: true
            cellWidth: 213
            cellHeight: 130
            model: files
            Keys.onReturnPressed: if (currentItem) picker.apply(currentItem.filePath)
            Keys.onEscapePressed: picker.visible = false

            delegate: Rectangle {
                required property string filePath
                required property url fileUrl
                required property int index
                width: grid.cellWidth - 8
                height: grid.cellHeight - 8
                radius: 8
                color: GridView.isCurrentItem ? "#89b4fa" : "#313244"

                Image {
                    anchors { fill: parent; margins: 3 }
                    source: fileUrl
                    sourceSize.width: 400
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    clip: true
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: grid.currentIndex = index
                    onClicked: picker.apply(filePath)
                }
            }
        }
    }
}
