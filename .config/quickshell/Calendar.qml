import Quickshell
import QtQuick
import QtQuick.Controls

PopupWindow {
    id: popup
    required property var bar
    property real center: bar.width / 2

    anchor.window: bar
    anchor.rect.x: center - width / 2
    anchor.rect.y: bar.height + 6
    implicitWidth: 280
    implicitHeight: 270
    color: "transparent"
    grabFocus: true                  // clicking outside closes it

    property date shown: new Date()

    function toggle(item) {
        if (!visible) {
            shown = new Date()
            center = item.mapToItem(null, item.width / 2, 0).x
        }
        visible = !visible
    }

    function move(step) {
        shown = new Date(shown.getFullYear(), shown.getMonth() + step, 1)
    }

    // A clickable arrow
    component Arrow: Text {
        property int step
        color: "#89b4fa"
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 20 }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: popup.move(parent.step)
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#1e1e2e"
        radius: 10
        border { width: 2; color: "#89b4fa" }

        Column {
            anchors { fill: parent; margins: 14 }
            spacing: 8

            Item {
                width: parent.width
                height: 24

                Arrow { text: "‹"; step: -1; anchors.left: parent.left }
                Text {
                    anchors.centerIn: parent
                    text: Qt.formatDate(popup.shown, "MMMM yyyy")
                    color: "#cdd6f4"
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 14; bold: true }
                }
                Arrow { text: "›"; step: 1; anchors.right: parent.right }
            }

            DayOfWeekRow {
                width: parent.width
                delegate: Text {
                    required property var model
                    text: model.shortName
                    horizontalAlignment: Text.AlignHCenter
                    color: "#a6adc8"
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 }
                }
            }

            MonthGrid {
                width: parent.width
                height: 180
                month: popup.shown.getMonth()
                year: popup.shown.getFullYear()

                delegate: Rectangle {
                    required property var model
                    radius: 6
                    color: model.today ? "#89b4fa" : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: model.day
                        color: model.today ? "#1e1e2e"
                               : model.month === popup.shown.getMonth() ? "#cdd6f4" : "#585b70"
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 }
                    }
                }
            }
        }
    }
}
