pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

// Shared MPRIS state, synchronized lyrics and the live spectrum.
// The bar widget is Spotify-only; other players are ignored when Spotify is idle.
Singleton {
    id: root
    function spotifyMatch(p) {
        return !!p && /spotify/i.test(String(p.desktopEntry ?? "") + " " + String(p.identity ?? "") + " " + String(p.dbusName ?? ""));
    }
    readonly property var spotifyPlayer: Mpris.players.values.find(p => spotifyMatch(p)) ?? null
    readonly property var player: spotifyPlayer
        ?? Mpris.players.values.find(p => p.isPlaying)
        ?? Mpris.players.values[0]
        ?? null
    readonly property bool isSpotify: spotifyMatch(player)
    readonly property bool hasPlayer: !!player
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string album: String(player?.metadata["xesam:album"] ?? "")
    readonly property string artwork: player?.trackArtUrl ?? ""
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string resource: String(player?.metadata["xesam:url"] ?? "")
    readonly property string embedded: String(player?.metadata["xesam:asText"] ?? "")
    readonly property string track: JSON.stringify([player?.dbusName, player?.uniqueId, artist, title])
    readonly property real duration: player?.lengthSupported ? player.length : 0
    readonly property real rate: player?.rate ?? 1
    readonly property var lyricTimeline: player?.positionSupported ? timeLyrics(lines, duration) : []
    property real lyricPosition: -1
    readonly property var levels: spectrum.levels
    // Bar widget style, toggled with a right click. Shared by every screen.
    property bool cavaMode: false
    property int serial: 0
    property string lastQuery: ""
    property bool readerReady: false
    property var lines: []

    // The sink is used to decide whether the spectrum should be running.
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink?.audio ?? null

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    function readPosition() { return player?.positionSupported ? player.position : -1 }

    function timeLyrics(source, trackDuration) {
        const timeline = []
        for (let index = 0; index < source.length; index++) {
            const [start, end, text, words] = source[index]
            if (!text.trim()) continue
            if (words.length) {
                timeline.push([start, text, words])
                continue
            }
            let next = index + 1
            while (next < source.length && source[next][0] <= start) next++
            const pattern = /\S+/g
            const tokens = []
            let token
            while ((token = pattern.exec(text)) !== null) tokens.push(token)
            const stop = Math.min(end > start ? end : Infinity, source[next]?.[0] ?? Infinity,
                trackDuration > start ? trackDuration : Infinity,
                start + Math.max(2, tokens.length * 0.8))
            const weights = tokens.map(token => Math.max(2, token[0].length))
            const total = weights.reduce((sum, count) => sum + count, 0)
            let elapsed = 0
            const estimated = tokens.map((token, i) => {
                const time = start + (stop - start) * elapsed / total
                elapsed += weights[i]
                return [time, start + (stop - start) * elapsed / total, token.index, token.index + token[0].length]
            })
            timeline.push([start, text, estimated])
        }
        return timeline
    }

    function sampleLyrics() { lyricPosition = lyricTimeline.length ? readPosition() : -1 }
    onLyricTimelineChanged: sampleLyrics()
    onPlayingChanged: sampleLyrics()
    onRateChanged: sampleLyrics()
    Connections {
        target: root.player
        function onPositionChanged() { root.sampleLyrics() }
    }
    Timer {
        interval: 40
        repeat: true
        running: root.playing && root.lyricTimeline.length > 0
        onTriggered: root.sampleLyrics()
    }

    function lookup() {
        if (!player || !readerReady || !isSpotify) return
        const metadata = {title, artist, album, url: resource, embedded, duration}
        const query = JSON.stringify(metadata)
        if (lastQuery === query) return
        lastQuery = query
        metadata.serial = ++serial
        reader.write(JSON.stringify(metadata) + "\n")
    }
    onTrackChanged: {
        ++serial
        lastQuery = ""
        lines = []
        Qt.callLater(lookup)
    }
    onResourceChanged: Qt.callLater(lookup)
    onEmbeddedChanged: Qt.callLater(lookup)
    onAlbumChanged: Qt.callLater(lookup)
    onDurationChanged: if (!lines.length) Qt.callLater(lookup)

    Process {
        id: reader
        command: [Quickshell.env("QUICKSHELL_PYTHON") || Quickshell.env("SHINONOME_PYTHON") || "python3",
            Quickshell.shellPath("helpers/lyrics.py")]
        stdinEnabled: true
        running: !!root.player && root.isSpotify
        onRunningChanged: if (!running) root.readerReady = false
        onStarted: {
            root.readerReady = true
            root.lastQuery = ""
            Qt.callLater(root.lookup)
        }
        stdout: SplitParser {
            onRead: line => {
                if (!line) return
                try {
                    const reply = JSON.parse(line)
                    if (reply.serial === root.serial) root.lines = reply.lines
                } catch (error) { console.warn("Quickshell media lyrics:", error.message) }
            }
        }
    }
    Spectrum {
        id: spectrum
        active: root.isSpotify && root.playing && !!root.audio && !root.audio.muted
        sinkName: root.sink?.name || ""
    }
}
