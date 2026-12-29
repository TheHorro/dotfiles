pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

Scope {
  id: root

  readonly property string fallbackWallpaper: "file://" + Quickshell.env("HOME")
                                              + "/.config/hypr/wallpapers/Nikko3.jpg"

  property string wallpaper: {
    const p = wallpaperFile.text().trim()
    if (p.length === 0)
      return fallbackWallpaper
    return p.startsWith("file://") ? p : "file://" + p
  }

  FileView {
    id: wallpaperFile
    path: Quickshell.env("HOME") + "/.cache/matugen/wallpaper"
    watchChanges: true
    onFileChanged: this.reload()
  }

  function lock() {
    if (!sessionLock.locked) {
      sessionLock.locked = true
      disableVrr()
    }
  }

  LockContext {
    id: lockContext
    onUnlocked: root.unlock()
  }

  // VRR off while locked: the lock screen redraws rarely, and with a fullscreen game behind it the
  // refresh rate drops so low that the panels flicker. The previous mode is restored on unlock.
  property int savedVrr: -1
  Process {
    id: vrrRead
    command: ["hyprctl", "-j", "getoption", "misc.vrr"]
    stdout: StdioCollector {
      onStreamFinished: {
        let mode = -1
        try {
          mode = JSON.parse(text).int
        } catch (e) {}
        // only remember a real mode; a second read while already off must not overwrite it
        if (mode > 0)
          root.savedVrr = mode
        if (mode > 0)
          Quickshell.execDetached(["hyprctl", "eval", "hl.config({ misc = { vrr = 0 } })"])
      }
    }
  }
  function disableVrr() {
    if (savedVrr <= 0)
      vrrRead.running = true
  }
  function restoreVrr() {
    if (savedVrr <= 0)
      return
    Quickshell.execDetached(["hyprctl", "eval", "hl.config({ misc = { vrr = " + savedVrr + " } })"])
    savedVrr = -1
  }

  // every unlock goes through here (password or "loginctl unlock-session");
  // WlSessionLock does not signal when we set locked = false ourselves
  function unlock() {
    sessionLock.locked = false
    restoreVrr()
  }

  WlSessionLock {
    id: sessionLock

    LockSurface {
      context: lockContext
      wallpaper: root.wallpaper
    }
  }

  // ---------- logind: replaces hypridle ----------
  // "loginctl lock-session" locks, "loginctl unlock-session" unlocks, and before suspend the
  // screen is locked first (a delay inhibitor holds the suspend until the lock is in place).

  // object path of this session, e.g. id "2" -> /org/freedesktop/login1/session/_32
  readonly property string sessionId: Quickshell.env("XDG_SESSION_ID") ?? ""
  readonly property string sessionPath: sessionId === "" ? "" :
                                                           "/org/freedesktop/login1/session/_3"
                                                           + sessionId.charAt(0) + sessionId.slice(
                                                             1)
  property bool sleeping: false

  Process {
    running: true
    command: ["gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1"]
    stdout: SplitParser {
      onRead: line => {
        const path = line.slice(0, line.indexOf(":"))
        const ours = root.sessionPath === "" || path === root.sessionPath
        if (line.includes(".Manager.PrepareForSleep (true"))
          root.prepareForSleep()
        else if (line.includes(".Manager.PrepareForSleep (false"))
          root.resumed()
        else if (ours && line.includes(".Session.Lock ("))
          root.lock()
        else if (ours && line.includes(".Session.Unlock ("))
          root.unlock()
      }
    }
  }

  // holds suspend back until the lock screen is up; stopped while sleeping
  Process {
    running: !root.sleeping
    command: ["systemd-inhibit", "--what=sleep", "--mode=delay", "--who=Quickshell",
      "--why=Lock the screen before suspend", "sleep", "infinity"]
  }

  function prepareForSleep() {
    if (sessionLock.secure) {
      sleeping = true
      // already locked, nothing to wait for
      return
    }
    lock()
    releaseTimer.restart()
  }

  // release the inhibitor once the compositor confirms the lock (or after 2 s at the latest)
  Timer {
    id: releaseTimer
    interval: 2000
    onTriggered: root.sleeping = true
  }
  Connections {
    target: sessionLock
    function onSecureStateChanged() {
      if (sessionLock.secure && releaseTimer.running) {
        releaseTimer.stop()
        // one more frame so the lock surface is actually drawn before the screen goes dark
        Qt.callLater(() => root.sleeping = true)
      }
    }
  }

  function resumed() {
    releaseTimer.stop()
    sleeping = false
    Hyprland.dispatch('hl.dsp.dpms({ action = "enable" })')
  }

  // qs ipc call lock lock
  IpcHandler {
    target: "lock"

    function lock(): void {
      root.lock()
    }

    function isLocked(): bool {
      return sessionLock.locked
    }
  }
}
