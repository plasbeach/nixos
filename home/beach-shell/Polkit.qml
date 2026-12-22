// Password prompt when an app asks for admin rights.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit
import qs.Common
import qs.Widgets

Scope {
    PolkitAgent {
        id: agent
    }
    LazyLoader {
        active: agent.isActive
        PanelWindow {
            id: win
            readonly property var flow: agent.flow
            screen: Ui.focusedScreen()
            WlrLayershell.namespace: "beach-panel"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "#80000000"

            Card {
                anchors.centerIn: parent
                width: 460
                height: body.implicitHeight + 48
                Column {
                    id: body
                    anchors.centerIn: parent
                    width: parent.width - 48
                    spacing: 14
                    Row {
                        spacing: 12
                        Icon { name: "shield_lock"; size: 28 }
                        Label { text: "Password needed"; height: 28; color: Theme.primary }
                    }
                    Label {
                        width: parent.width
                        wrapMode: Text.Wrap
                        text: win.flow?.message ?? ""
                    }
                    Field {
                        id: field
                        width: parent.width
                        icon: "key"
                        hint: win.flow?.inputPrompt || "Password"
                        password: !(win.flow?.responseVisible ?? false)
                        enabled: win.flow?.isResponseRequired ?? false
                        onAccepted: {
                            win.flow.submit(text);
                            text = "";
                        }
                        onEnabledChanged: if (enabled) input.forceActiveFocus()
                        input.focus: true
                        Keys.onEscapePressed: win.flow.cancelAuthenticationRequest()
                    }
                    Label {
                        width: parent.width
                        visible: text
                        wrapMode: Text.Wrap
                        color: win.flow?.supplementaryIsError || win.flow?.failed ? Theme.error : Theme.dim
                        text: win.flow?.supplementaryMessage || (win.flow?.failed ? "Wrong password, try again" : "")
                    }
                    Row {
                        anchors.right: parent.right
                        spacing: 8
                        Btn { text: "Cancel"; onClicked: win.flow.cancelAuthenticationRequest() }
                        Btn { text: "OK"; active: true; onClicked: field.accepted() }
                    }
                }
            }
        }
    }
}
