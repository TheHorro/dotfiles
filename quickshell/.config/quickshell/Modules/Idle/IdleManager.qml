import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Hyprland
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
  // Check again only when focus, workspace or fullscreen state changes
  Connections {
    target: Hyprland
    enabled: root.active
    function onRawEvent(event) {
      if (["fullscreen", "activewindowv2", "workspacev2", "closewindow"].includes(event.name))
        fsDebounce.restart()
    }
  }
  Timer {
    id: fsDebounce
    interval: 200
    onTriggered: fsProc.running = true
  }
  Component.onCompleted: fsProc.running = true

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

  function run(...cmd) {
    Quickshell.execDetached(cmd)
  }
  function dpms(action) {
    run("hyprctl", "dispatch", 'hl.dsp.dpms({ action = "' + action + '" })')
  }

  // dim screen, keyboard backlight off
  IdleMonitor {
    enabled: root.active
    timeout: 150
    onIsIdleChanged: {
      if (isIdle) {
        root.run("brightnessctl", "-s", "set", "25")
        root.run("brightnessctl", "-sd", "rgb:kbd_backlight", "set", "0")
      } else {
        root.run("brightnessctl", "-r")
        root.run("brightnessctl", "-rd", "rgb:kbd_backlight")
      }
    }
  }

  // lock
  IdleMonitor {
    enabled: root.active
    timeout: 600
    onIsIdleChanged: if (isIdle)
                       root.run("loginctl", "lock-session")
  }

  // screen off
  IdleMonitor {
    enabled: root.active
    timeout: 600
    onIsIdleChanged: {
      // Waking is left to Hyprland (mouse_move/key_press_enables_dpms).
      // "Not idle" is also reported when an inhibitor appears (e.g. a
      // short media playback), which used to switch the screens back on.
      if (isIdle) {
        root.dpms("disable")
      } else {
        console.log("idle: resumed (mediaPlaying=" + root.mediaPlaying
                    + ", fullscreen=" + root.fullscreenActive + ")")
        root.run("brightnessctl", "-r")
      }
    }
  }
}
