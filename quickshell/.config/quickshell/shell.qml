pragma ComponentBehavior: Bound

import Quickshell
import qs.Modules.Bar
import qs.Modules.Idle
import qs.Modules.Lock
import qs.Modules.Osd
import qs.Modules.ControlCenter
import qs.Modules.Notifications
import qs.Modules.SessionMenu
import qs.Modules.Launcher
import qs.Modules.Overview
import qs.Modules.Switcher
import qs.Modules.Polkit

ShellRoot {
  Bar {}
  IdleManager {}
  LockScreen {}
  Osd {}
  ControlCenter {
    id: controlCenter
    onSessionMenuRequested: sessionMenu.open = true
  }
  NotificationPopups {
    onOpenCenter: controlCenter.open = true
  }
  SessionMenu {
    id: sessionMenu
  }
  Launcher {
    id: launcher
  }
  Overview {
    onSearchRequested: text => launcher.show(text)
  }
  Switcher {}
  PolkitDialog {}
}
