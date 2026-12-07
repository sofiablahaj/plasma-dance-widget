import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation
    Layout.minimumWidth: Kirigami.Units.gridUnit * 4
    Layout.minimumHeight: Kirigami.Units.gridUnit * 4

    property real currentTrackBpm: Plasmoid.configuration.fallbackBpm
    property string bpmCommand: "sh -c 'for bus in $(gdbus call --session --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus --method org.freedesktop.DBus.ListNames 2>/dev/null | grep -oE \"org\\.mpris\\.MediaPlayer2\\.[A-Za-z0-9_.-]+\" | sort -u); do meta=$(gdbus call --session --dest \"$bus\" --object-path /org/mpris/MediaPlayer2 --method org.freedesktop.DBus.Properties.Get org.mpris.MediaPlayer2.Player Metadata 2>/dev/null); bpm=$(printf \"%s\" \"$meta\" | grep -oE \"'\''xesam:(audio)?BPM|bpm'\'':[[:space:]]*<[^>]+>[[:space:]]*[0-9]+(\\.[0-9]+)?\" | grep -oE \"[0-9]+(\\.[0-9]+)?$\" | head -n1); if [ -n \"$bpm\" ]; then echo \"$bpm\"; exit 0; fi; done'"

    readonly property real targetSpeed: {
        var base = Plasmoid.configuration.baseGifBpm > 0 ? Plasmoid.configuration.baseGifBpm : 120.0
        return Math.max(0.1, Math.min(5.0, currentTrackBpm / base))
    }

    Mpris.Mpris2Model {
        id: mprisModel
    }

    readonly property var currentPlayer: mprisModel.currentPlayer
    readonly property bool isPlaying: currentPlayer && currentPlayer.playbackStatus === Mpris.PlaybackStatus.Playing

    Plasma5Support.DataSource {
        id: bpmExec
        engine: "executable"
        interval: 2000
        connectedSources: [root.bpmCommand]

        onNewData: function(sourceName, data) {
            var out = (data["stdout"] || "").trim()
            var parsed = parseFloat(out)
            if (!isNaN(parsed) && parsed > 0) {
                root.currentTrackBpm = parsed
            } else {
                root.currentTrackBpm = Plasmoid.configuration.fallbackBpm
            }
        }
    }

    fullRepresentation: Item {
        AnimatedImage {
            id: gifViewer
            anchors.fill: parent
            fillMode: Image.PreserveAspectFit
            source: Plasmoid.configuration.gifSource
            speed: root.targetSpeed
            playing: Plasmoid.configuration.pauseWhenStopped ? root.isPlaying : true
            asynchronous: true
            cache: false
        }

        Kirigami.PlaceholderMessage {
            anchors.centerIn: parent
            width: parent.width - Kirigami.Units.largeSpacing * 2
            visible: gifViewer.status !== Image.Ready
            text: "No GIF Selected"
            explanation: "Right-click → Configure to choose a GIF"
        }

        PlasmaCore.ToolTipArea {
            anchors.fill: parent
            mainText: currentPlayer ? (currentPlayer.track || "Media Playing") : "No Active Player"
            subText: "BPM: " + Math.round(root.currentTrackBpm) + " (" + root.targetSpeed.toFixed(2) + "x speed)"
        }
    }
}