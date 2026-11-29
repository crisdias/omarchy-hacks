import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    PanelWindow {
        id: panel
        screen: Hyprland.focusedMonitor ? Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor.name) : null
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "#dd17191d"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        property var windows: {
            let ws = Hyprland.focusedWorkspace;
            return Hyprland.toplevels.values.filter(w => w.workspace && ws && w.workspace.id === ws.id && w.wayland);
        }
        function iconFor(toplevel) {
            let appId = toplevel.wayland ? toplevel.wayland.appId : "";
            let entry = DesktopEntries.heuristicLookup(appId);
            let icon = entry && entry.icon ? entry.icon : appId;
            if (icon.startsWith("/")) return "file://" + icon;
            let source = Quickshell.iconPath(icon, true);
            return source || Quickshell.iconPath("application-x-executable", true);
        }
        property string selectedAddress: ""
        Timer {
            id: focusSelected
            interval: 150
            onTriggered: {
                Quickshell.execDetached(["hyprctl", "dispatch", 'hl.dsp.focus({ window = "address:' + panel.selectedAddress + '" })']);
                Qt.quit();
            }
        }
        Component.onCompleted: { Hyprland.refreshToplevels(); Hyprland.refreshWorkspaces(); }
        Shortcut { sequence: "Escape"; onActivated: Qt.quit() }
        MouseArea { anchors.fill: parent; onClicked: Qt.quit() }
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 40; spacing: 20
            Text { text: "Janelas deste desktop"; color: "white"; font.pixelSize: 24; font.bold: true; Layout.alignment: Qt.AlignHCenter }
            GridLayout {
                Layout.fillWidth: true; Layout.fillHeight: true
                columns: Math.max(1, Math.ceil(Math.sqrt(panel.windows.length * panel.width / panel.height)))
                rows: Math.max(1, Math.ceil(panel.windows.length / columns))
                columnSpacing: 18; rowSpacing: 18
                Repeater {
                    model: panel.windows
                    Rectangle {
                        required property var modelData
                        Layout.fillWidth: true; Layout.fillHeight: true
                        color: "#30343c"; radius: 10; border.color: mouse.containsMouse ? "#9bcaff" : "#626875"; border.width: mouse.containsMouse ? 3 : 1
                        ColumnLayout {
                            anchors.fill: parent; anchors.margins: 10; spacing: 8
                            ScreencopyView { Layout.fillWidth: true; Layout.fillHeight: true; captureSource: modelData.wayland; live: true }
                            RowLayout {
                                Layout.alignment: Qt.AlignHCenter
                                Layout.maximumWidth: parent.width
                                spacing: 8
                                Image {
                                    Layout.preferredWidth: 20; Layout.preferredHeight: 20
                                    fillMode: Image.PreserveAspectFit
                                    source: panel.iconFor(modelData)
                                }
                                Text {
                                    Layout.maximumWidth: Math.max(0, parent.parent.width - 28)
                                    text: modelData.title; color: "white"; elide: Text.ElideRight; font.pixelSize: 14
                                }
                            }
                        }
                        MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; onClicked: { panel.selectedAddress = modelData.address.startsWith("0x") ? modelData.address : "0x" + modelData.address; panel.visible = false; focusSelected.start(); } }
                    }
                }
            }
            Text { visible: panel.windows.length === 0; text: "Nenhuma janela neste desktop"; color: "white"; Layout.alignment: Qt.AlignHCenter }
        }
    }
}
