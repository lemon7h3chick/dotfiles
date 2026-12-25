import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick

Scope {
    NotificationServer {
        id: server
        bodySupported: true
        onNotification: n => n.tracked = true
    }

    PanelWindow {
        visible: server.trackedNotifications.values.length > 0
        anchors { top: true; right: true }
        margins { top: 8; right: 8 }
        implicitWidth: 320
        implicitHeight: Math.max(1, column.implicitHeight)
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay

        Column {
            id: column
            width: parent.width
            spacing: 8

            Repeater {
                model: server.trackedNotifications

                Rectangle {
                    id: card
                    required property var modelData
                    readonly property bool critical: modelData.urgency === NotificationUrgency.Critical

                    width: column.width
                    height: content.implicitHeight + 24
                    radius: 10
                    color: "#1e1e2e"
                    border { width: 2; color: critical ? "#f38ba8" : "#89b4fa" }

                    Column {
                        id: content
                        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 12 }
                        spacing: 4

                        Text {
                            width: parent.width
                            text: card.modelData.summary
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                            color: "#cdd6f4"
                            font { family: "JetBrainsMono Nerd Font"; pixelSize: 14; bold: true }
                        }

                        Text {
                            width: parent.width
                            visible: text !== ""
                            text: card.modelData.body
                            wrapMode: Text.Wrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                            color: "#a6adc8"
                            font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 }
                        }
                    }

                    Timer {
                        interval: 3500
                        running: !card.critical
                        onTriggered: card.modelData.expire()
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: card.modelData.dismiss()
                    }
                }
            }
        }
    }
}
