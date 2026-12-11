pragma ComponentBehavior: Bound

import Quickshell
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
    if (!sessionLock.locked)
      sessionLock.locked = true
  }

  LockContext {
    id: lockContext
    onUnlocked: sessionLock.locked = false
  }

  WlSessionLock {
    id: sessionLock

    LockSurface {
      context: lockContext
      wallpaper: root.wallpaper
    }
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
