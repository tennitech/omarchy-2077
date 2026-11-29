pragma ComponentBehavior: Bound

import QtQuick
import QtMultimedia

// One preloaded SoundEffect per event: decoded once, played from memory
// (ADR-008). An imported pack links the events it has no file for to the
// default pack; a file Qt cannot read also falls back to the default one.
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
      // The pack whose file for this event failed to load, if any.
      property string failedPack: ""

      source: player.service.packUrl(effect.failedPack === player.service.pack ? "default" : player.service.pack,
                                     effect.modelData)
      volume: player.service.volume
      onStatusChanged: {
        if (effect.status === SoundEffect.Error && player.service.pack !== "default"
            && effect.failedPack !== player.service.pack) {
          effect.failedPack = player.service.pack
        }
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
