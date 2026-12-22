import QtQuick
import Quickshell.Services.Pipewire
import qs.Common
import qs.Services
import qs.Widgets

Page {
    id: root
    title: "Sound"

    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isStream && n.isSink)
    PwObjectTracker { objects: root.streams }

    header: Btn {
        icon: "tune"
        onClicked: {
            Ui.launch(["pavucontrol"]);
            Ui.close();
        }
    }

    component Heading: Label {
        height: 30
        color: Theme.dim
    }

    Heading { text: "Output" }
    Slide {
        width: parent.width
        value: Audio.volume
        onMoved: v => Audio.set(v)
    }
    Repeater {
        model: Audio.outputs
        ListRow {
            required property var modelData
            width: parent.width
            icon: "speaker"
            title: modelData.description || modelData.name
            selected: modelData === Audio.sink
            onClicked: Pipewire.preferredDefaultAudioSink = modelData
        }
    }
    Heading { text: "Microphone" }
    Repeater {
        model: Audio.inputs
        ListRow {
            required property var modelData
            width: parent.width
            icon: selected && Audio.micMuted ? "mic_off" : "mic"
            title: modelData.description || modelData.name
            selected: modelData === Audio.source
            onClicked: Pipewire.preferredDefaultAudioSource = modelData
        }
    }
    Heading {
        visible: root.streams.length > 0
        text: "Apps"
    }
    Repeater {
        model: root.streams
        Column {
            required property var modelData
            width: parent.width
            Label {
                width: parent.width
                text: modelData.properties["application.name"] || modelData.description || modelData.name
            }
            Slide {
                width: parent.width
                value: modelData.audio?.volume ?? 0
                onMoved: v => modelData.audio.volume = v
            }
        }
    }
}
