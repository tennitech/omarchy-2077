pragma ComponentBehavior: Bound

import QtQuick
import QtMultimedia

// One preloaded SoundEffect per event: decoded once, played from memory
// (ADR-008). A pack that lacks an event, or holds a file Qt cannot read,
// falls back to the default pack for that event.
Item {
  id: player

  required property var service

  Component.onCompleted: player.service.playerReady = true
  Component.onDestruction: player.service.playerReady = false

  Instantiator {
    model: player.service.events

    delegate: SoundEffect {
      id: effect

      required property string modelData
      property bool fallback: false

      source: player.service.packUrl(effect.fallback ? "default" : player.service.pack, effect.modelData)
      volume: player.service.volume
      onStatusChanged: {
        if (effect.status === SoundEffect.Error && !effect.fallback && player.service.pack !== "default") {
          effect.fallback = true
        }
      }
      onSourceChanged: {
        if (effect.fallback && player.service.pack === "default") effect.fallback = false
      }

      property Connections requests: Connections {
        target: player.service

        function onPlayRequested(event: string) {
          if (event === effect.modelData && effect.status === SoundEffect.Ready) effect.play()
        }
      }
    }
  }
}
