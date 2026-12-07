import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.mpris as Mpris
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation
    Layout.minimumWidth: Kirigami.Units.gridUnit * 4
    Layout.minimumHeight: Kirigami.Units.gridUnit * 4

    // Track state
    property real currentTrackBpm: Plasmoid.configuration.fallbackBpm
    property string lastTrackId: ""

    // Calculate playback speed multiplier: (Track BPM / GIF Native BPM)
    readonly property real targetSpeed: {
        var base = Plasmoid.configuration.baseGifBpm > 0 ? Plasmoid.configuration.baseGifBpm : 120.0
        return Math.max(0.1, Math.min(5.0, currentTrackBpm / base))
    }

    // Plasma 6 MPRIS2 Data Model
    Mpris.Mpris2Model {
        id: mprisModel
    }

    readonly property var currentPlayer: mprisModel.currentPlayer
    readonly property bool isPlaying: currentPlayer && currentPlayer.playbackStatus === Mpris.PlaybackStatus.Playing

    // Watch for track or metadata changes
    Connections {
        target: currentPlayer
        ignoreUnknownSignals: true

        function onMetadataChanged() {
            updateBpmFromMetadata()
        }
        function onTrackChanged() {
            updateBpmFromMetadata()
        }
    }

    function updateBpmFromMetadata() {
        if (!currentPlayer || !currentPlayer.metadata) {
            currentTrackBpm = Plasmoid.configuration.fallbackBpm
            return
        }

        var meta = currentPlayer.metadata
        var title = meta["xesam:title"] || ""
        var artist = (meta["xesam:artist"] && meta["xesam:artist"].length > 0) ? meta["xesam:artist"][0] : ""
        var trackKey = artist + " - " + title

        // 1. Check standard MPRIS BPM keys (supported by Strawberry, Mixxx, MPD, etc.)
        var rawBpm = meta["xesam:audioBPM"] || meta["xesam:bpm"] || meta["bpm"] || meta["audioBPM"]
        if (rawBpm && Number(rawBpm) > 0) {
            currentTrackBpm = Number(rawBpm)
            lastTrackId = trackKey
            return
        }

        // 2. If track changed and no local BPM tag exists, fetch via web API or use fallback
        if (trackKey !== lastTrackId && title !== "") {
            lastTrackId = trackKey
            currentTrackBpm = Plasmoid.configuration.fallbackBpm
            fetchExternalBpm(artist, title)
        }
    }

    // Optional: Query Deezer public search API (no API key required) for track BPM
    function fetchExternalBpm(artist, title) {
        if (!artist || !title) return

        var query = encodeURIComponent('artist:"' + artist + '" track:"' + title + '"')
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE && xhr.status === 200) {
                try {
                    var res = JSON.parse(xhr.responseText)
                    if (res.data && res.data.length > 0 && res.data[0].id) {
                        fetchDeezerTrackDetails(res.data[0].id)
                    }
                } catch (e) {
                    console.warn("BPM lookup parse error:", e)
                }
            }
        }
        xhr.open("GET", "https://api.deezer.com/search?q=" + query + "&limit=1")
        xhr.send()
    }

    function fetchDeezerTrackDetails(trackId) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE && xhr.status === 200) {
                try {
                    var track = JSON.parse(xhr.responseText)
                    if (track.bpm && track.bpm > 0) {
                        currentTrackBpm = Number(track.bpm)
                    }
                } catch (e) {
                    console.warn("Deezer track detail error:", e)
                }
            }
        }
        xhr.open("GET", "https://api.deezer.com/track/" + trackId)
        xhr.send()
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

        // Placeholder shown when no GIF is configured
        Kirigami.PlaceholderMessage {
            anchors.centerIn: parent
            width: parent.width - Kirigami.Units.largeSpacing * 2
            visible: gifViewer.status !== Image.Ready
            text: "No GIF Selected"
            explanation: "Right-click → Configure to choose a GIF"
        }

        // Tooltip showing active BPM & speed multiplier
        PlasmaCore.ToolTipArea {
            anchors.fill: parent
            mainText: currentPlayer ? (currentPlayer.track || "Media Playing") : "No Active Player"
            subText: "BPM: " + Math.round(root.currentTrackBpm) + " (" + root.targetSpeed.toFixed(2) + "x speed)"
        }
    }
}
