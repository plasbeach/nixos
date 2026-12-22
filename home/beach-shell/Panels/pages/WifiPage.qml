import QtQuick
import Quickshell.Networking
import qs.Common
import qs.Services
import qs.Widgets

Page {
    id: root
    title: "Wifi"
    property var asking: null // network waiting for a password
    property string problem: ""

    // look for networks only while this page is open
    Binding {
        target: Net.wifi
        when: Net.wifi !== null
        property: "scannerEnabled"
        value: true
        restoreMode: Binding.RestoreBindingOrValue
    }

    function use(n) {
        problem = "";
        asking = null;
        if (n.connected)
            n.disconnect();
        else if (n.known || Net.isOpen(n))
            n.connect();
        else if (Net.isEnterprise(n)) {
            // username + certificate: NetworkManager's own editor
            Ui.launch(["nm-connection-editor", "--create", "--type=802-11-wireless"]);
            Ui.close();
        } else
            asking = n;
    }

    header: [
        Btn {
            icon: "tune"
            onClicked: {
                Ui.launch(["nm-connection-editor"]);
                Ui.close();
            }
        },
        Btn {
            text: Networking.wifiEnabled ? "On" : "Off"
            active: Networking.wifiEnabled
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
    ]

    Label {
        visible: Net.networks.length === 0
        height: 40
        text: !Net.wifi ? "No wifi card found" : Networking.wifiEnabled ? "Looking for networks..." : "Wifi is off"
        color: Theme.dim
    }
    Label {
        visible: root.problem
        text: root.problem
        color: Theme.error
    }
    Repeater {
        model: Net.networks
        Column {
            id: net
            required property var modelData
            width: parent.width
            spacing: 6
            Connections {
                target: net.modelData
                function onConnectionFailed(reason) {
                    root.problem = `${net.modelData.name}: ${ConnectionFailReason.toString(reason)}`;
                    if (reason === ConnectionFailReason.NoSecrets || reason === ConnectionFailReason.WifiAuthTimeout)
                        root.asking = net.modelData;
                }
            }
            ListRow {
                width: parent.width
                icon: Net.signalIcon(net.modelData.signalStrength)
                title: net.modelData.name
                sub: net.modelData.stateChanging ? "..." : net.modelData.connected ? "connected" : net.modelData.known ? "saved" : ""
                strong: net.modelData.connected
                selected: net.modelData.connected
                onClicked: root.use(net.modelData)
                Icon {
                    visible: !Net.isOpen(net.modelData) && !net.modelData.known
                    name: "lock"
                    size: 16
                    color: Theme.dim
                    height: 34
                }
                Btn {
                    visible: net.modelData.known && !net.modelData.connected
                    icon: "delete"
                    color: "transparent"
                    onClicked: net.modelData.forget()
                }
            }
            Field {
                visible: root.asking === net.modelData
                width: parent.width
                icon: "key"
                hint: "Password"
                password: true
                onVisibleChanged: if (visible) input.forceActiveFocus()
                onAccepted: {
                    net.modelData.connectWithPsk(text);
                    text = "";
                    root.asking = null;
                }
            }
        }
    }
}
