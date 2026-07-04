import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts

import "config.js" as Config

Scope {
    id: root

    property bool centerOpen: false  // Added: missing property

    ListModel {                      // Added: history was never defined
        id: history
    }

    NotificationServer {
        id: server
        actionsSupported: true
        bodySupported: true
        imageSupported: true

        onNotification: n => {
            history.insert(0, {
                summary: n.summary,
                body: n.body,
                appName: n.appName,
                urgency: n.urgency,
                time: Qt.formatDateTime(new Date(), "HH:mm")
            });
            n.tracked = true;
        }
    }

    IpcHandler {
        target: "notifications"
        function toggle(): void {
            root.centerOpen = !root.centerOpen;  // Fixed: conterOpen -> centerOpen
        }
        function show(): void {
            root.centerOpen = true;
        }
        function hide(): void {
            root.centerOpen = false;
        }
    }

    // Popup notifications
    PanelWindow {
        anchors {
            top: true
            right: true
        }
        margins {
            top: 36
            right: 6
        }

        implicitWidth: 380
        implicitHeight: Math.max(1, column.implicitHeight)
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        ColumnLayout {
            id: column
            width: parent.width
            spacing: 10

            Repeater {
                model: server.trackedNotifications

                delegate: Rectangle {
                    id: card
                    required property var modelData

                    Timer {
                        running: card.modelData.urgency !== NotificationUrgency.Critical
                        interval: Config.notifications.timeout
                        onTriggered: card.modelData.dismiss()
                    }

                    Layout.fillWidth: true
                    Layout.preferredHeight: 60
                    radius: 8
                    color: Config.colors.bg
                    border.width: 2
                    // Fixed: added missing : after ternary condition
                    border.color: modelData.urgency === NotificationUrgency.Critical ? Config.colors.red : Config.colors.purple

                    RowLayout {
                        id: layout
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Image {
                            Layout.preferredHeight: 36
                            Layout.preferredWidth: 36
                            Layout.alignment: Qt.AlignTop
                            fillMode: Image.PreserveAspectFit
                            visible: source.toString() !== ""
                            // Fixed: modelDate -> modelData
                            source: card.modelData.image || card.modelData.appIcon || ""
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: card.modelData.summary
                                color: Config.colors.cyan
                                font.family: Config.bar.fontFamily
                                font.pixelSize: Config.bar.fontSize
                                font.bold: true
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: card.modelData.body
                                color: Config.colors.fg
                                font.family: Config.bar.fontFamily
                                font.pixelSize: Config.bar.fontSize - 2
                                wrapMode: Text.WordWrap
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: card.modelData.dismiss()
                    }
                }
            }
        }
    }

    // Notification center
    PanelWindow {
        visible: root.centerOpen
        anchors {
            top: true
            right: true
        }
        margins {
            top: 36
            right: 6
        }

        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        implicitWidth: 380
        implicitHeight: centerCol.implicitHeight + 24

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: Config.colors.bg
            border.width: 2
            border.color: Config.colors.purple

            ColumnLayout {
                id: centerCol
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: "Notifications"
                        color: Config.colors.cyan
                        font.family: Config.bar.fontFamily
                        font.pixelSize: Config.bar.fontSize + 2
                        font.bold: true
                    }

                    Text {
                        text: "Clear all"
                        visible: history.count > 0
                        color: Config.colors.red
                        font.family: Config.bar.fontFamily
                        font.pixelSize: Config.bar.fontSize - 2

                        MouseArea {
                            anchors.fill: parent
                            onClicked: history.clear()  // Fixed: added ()
                        }
                    }
                }

                Repeater {
                    model: history

                    delegate: Rectangle {
                        required property int index
                        required property string summary
                        required property string body
                        required property string appName
                        required property int urgency
                        required property string time

                        Layout.fillWidth: true
                        Layout.preferredHeight: notifContent.implicitHeight + 16
                        radius: 6
                        color: Config.colors.bg
                        border.width: 1
                        border.color: urgency === NotificationUrgency.Critical ? Config.colors.red : "transparent"

                        ColumnLayout {
                            id: notifContent
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 2

                            RowLayout {
                                Layout.fillWidth: true

                                Text {
                                    Layout.fillWidth: true
                                    text: summary
                                    color: Config.colors.cyan
                                    font.family: Config.bar.fontFamily
                                    font.pixelSize: Config.bar.fontSize
                                    font.bold: true
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: time
                                    color: Config.colors.fg
                                    font.family: Config.bar.fontFamily
                                    font.pixelSize: Config.bar.fontSize - 3
                                    opacity: 0.7
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: body
                                color: Config.colors.fg
                                font.family: Config.bar.fontFamily
                                font.pixelSize: Config.bar.fontSize - 2
                                wrapMode: Text.WordWrap
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: history.remove(index)
                        }
                    }
                }

                // Added: Empty state message
                Text {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignHCenter
                    visible: history.count === 0
                    text: "No notifications"
                    color: Config.colors.fg
                    font.family: Config.bar.fontFamily
                    font.pixelSize: Config.bar.fontSize
                    opacity: 0.5
                    padding: 20
                }
            }
        }
    }
}
