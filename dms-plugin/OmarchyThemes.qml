import QtQuick
import Quickshell
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.Plugins

// Bar button and popout for the omarchy-lite command, which does all the work.
// Right-click the button for the next wallpaper.
PluginComponent {
    id: root

    readonly property string tool: Quickshell.env("HOME") + "/.local/bin/omarchy-lite"
    property var themes: []
    property string busy: ""
    property string problem: ""

    function refresh() {
        Proc.runCommand("omarchyThemes.list", [tool, "list", "--json"], (output, code) => {
            if (code !== 0) {
                root.problem = "omarchy-lite list failed";
                return;
            }
            root.themes = JSON.parse(output);
        }, 0);
    }

    function pick(theme) {
        if (busy)
            return;
        busy = theme;
        problem = "";
        Proc.runCommand("omarchyThemes.set", [tool, "set", theme], (output, code) => {
            root.busy = "";
            if (code !== 0)
                root.problem = "Could not switch to " + theme;
            root.refresh();
        }, 0, 60000);
    }

    function nextWallpaper() {
        Proc.runCommand("omarchyThemes.next", [tool, "next"], null, 0);
    }

    Component.onCompleted: refresh()
    pillRightClickAction: () => nextWallpaper()
    popoutWidth: 680
    popoutHeight: 620

    horizontalBarPill: Component {
        DIcon {
            name: root.busy ? "hourglass_top" : "palette"
            size: root.iconSize
            color: Theme.primary
        }
    }

    verticalBarPill: horizontalBarPill

    popoutContent: Component {
        PopoutComponent {
            id: popout

            headerText: "Omarchy themes"
            detailsText: root.problem || (root.busy ? "Switching to " + root.busy + "…" : "Click a theme. Right-click the bar button for the next wallpaper.")
            Component.onCompleted: root.refresh()

            GridView {
                id: grid

                width: parent.width
                height: root.popoutHeight - popout.headerHeight - popout.detailsHeight - Theme.spacingL * 2
                clip: true
                cellWidth: Math.floor(width / 3)
                cellHeight: 158
                model: root.themes
                boundsBehavior: Flickable.StopAtBounds

                delegate: Item {
                    id: cell

                    required property var modelData

                    width: grid.cellWidth
                    height: grid.cellHeight

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 5
                        radius: 14
                        color: cell.modelData.background
                        border.width: cell.modelData.current ? 3 : 1
                        border.color: cell.modelData.current ? Theme.primary : Theme.outline
                        opacity: root.busy && root.busy !== cell.modelData.id ? 0.4 : 1
                        scale: mouse.containsMouse ? 1.03 : 1

                        Behavior on scale {
                            NumberAnimation {
                                duration: 120
                            }
                        }

                        Image {
                            id: shot

                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.margins: 6
                            height: 92
                            source: cell.modelData.preview ? "file://" + cell.modelData.preview : ""
                            sourceSize.width: 420
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }

                        StyledText {
                            id: label

                            anchors.top: shot.bottom
                            anchors.topMargin: 5
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            text: cell.modelData.name
                            color: cell.modelData.foreground
                            font.pixelSize: Theme.fontSizeSmall
                        }

                        Row {
                            anchors.top: label.bottom
                            anchors.topMargin: 4
                            anchors.left: label.left
                            spacing: 4

                            Repeater {
                                model: cell.modelData.swatches

                                Rectangle {
                                    required property string modelData

                                    width: 10
                                    height: 10
                                    radius: 5
                                    color: modelData
                                }
                            }
                        }

                        MouseArea {
                            id: mouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.pick(cell.modelData.id)
                        }
                    }
                }
            }
        }
    }
}
