import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.Services

Scope {
  id: root

  readonly property bool active: !Controls.caffeine

  property var ignoredPlayers: ["spotify"]

  readonly property bool mediaPlaying: Mpris.players.values.some(p => p.isPlaying &&
                                                                      !root.ignoredPlayers.includes((
                                                                                                      p.identity
                                                                                                      || "").toLowerCase(
                                                                                                      )))

  property bool fullscreenActive: false
  readonly property bool busy: mediaPlaying || fullscreenActive

  // fullscreen check for games / players without MPRIS
  Process {
    id: fsProc
    command: ["hyprctl", "activewindow", "-j"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          root.fullscreenActive = (JSON.parse(text).fullscreen || 0) > 0
        } catch (e) {
          root.fullscreenActive = false
        }
      }
    }
  }
  Timer {
    interval: 5000
    running: root.active
    repeat: true
    onTriggered: fsProc.running = true
  }

  // tiny invisible window that carries the inhibitor
  PanelWindow {
    id: inhibitWin
    implicitWidth: 1
    implicitHeight: 1
    color: "transparent"
    mask: Region {}
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
  }

  IdleInhibitor {
    enabled: root.active && root.busy
    window: inhibitWin
  }

  function sh(cmd) {
    Quickshell.execDetached(["sh", "-c", cmd])
  }

  // dim screen, keyboard backlight off
  IdleMonitor {
    enabled: root.active
    timeout: 150
    onIsIdleChanged: {
      if (isIdle) {
        root.sh("brightnessctl -s set 25")
        root.sh("brightnessctl -sd rgb:kbd_backlight set 0")
      } else {
        root.sh("brightnessctl -r")
        root.sh("brightnessctl -rd rgb:kbd_backlight")
      }
    }
  }

  // lock
  IdleMonitor {
    enabled: root.active
    timeout: 600
    onIsIdleChanged: if (isIdle)
                       root.sh("loginctl lock-session")
  }

  // screen off
  IdleMonitor {
    enabled: root.active
    timeout: 600
    onIsIdleChanged: {
      if (isIdle)
        root.sh("hyprctl dispatch 'hl.dsp.dpms({ action = \"disable\" })'")
      else
        root.sh("hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })' && brightnessctl -r")
    }
  }
}
