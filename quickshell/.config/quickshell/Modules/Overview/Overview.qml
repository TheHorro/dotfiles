pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.Services

// Workspace overview with live window previews (Super+Tab)
//   click a window: focus it      middle-click: close it
//   drag a window onto another workspace: move it there
//   click an empty spot: go to that workspace     start typing: search in the launcher
Scope {
  id: root

  property bool open: false
  property int minWorkspaces: 5        // always show at least workspaces 1..5 of this monitor
  property real cardWidth: 420
  signal searchRequested(string text)

  readonly property var monitor: Hyprland.focusedMonitor
  readonly property real monW: monitor ? monitor.width / monitor.scale : 1920
  readonly property real monH: monitor ? monitor.height / monitor.scale : 1080
  readonly property real scale: cardWidth / monW

  // workspaces of the focused monitor, padded with empty ones
  readonly property var workspaces: {
    const own = Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === monitor).sort((a,
                                                                                                b) => a.id
                                                                                                      - b.id)
    const out = own.map(w => ({
      id: w.id,
      name: w.name,
      ws: w
    }))
    const ids = own.map(w => w.id)
    const first = ids.length > 0 ? Math.min(...ids) : 1
    for (let id = first; out.length < minWorkspaces; id++)
      if (!ids.includes(id))
        out.push({
                   id: id,
                   name: String(id),
                   ws: null
                 })
    return out.sort((a, b) => a.id - b.id)
  }

  function toggle() {
    open = !open
  }

  onOpenChanged: if (open) {
                   Hyprland.refreshToplevels()
                   Hyprland.refreshWorkspaces()
                 }

  function dispatch(cmd) {
    Hyprland.dispatch(cmd)
  }
  function focusWindow(t) {
    open = false
    dispatch('hl.dsp.focus({ window = "address:0x' + t.address + '" })')
  }
  function focusWorkspace(id) {
    open = false
    dispatch("hl.dsp.focus({ workspace = " + id + " })")
  }
  function moveWindow(t, id) {
    dispatch('hl.dsp.window.move({ workspace = ' + id + ', window = "address:0x' + t.address
             + '", follow = false })')
    refreshLater.restart()
  }
  Timer {
    id: refreshLater
    interval: 100
    onTriggered: Hyprland.refreshToplevels()
  }

  IpcHandler {
    target: "overview"
    function toggle(): void {
      root.toggle()
    }
    function close(): void {
      root.open = false
    }
  }

  PanelWindow {
    id: win
    visible: root.open
    screen: Quickshell.screens.find(s => s.name === root.monitor?.name) ?? Quickshell.screens[0]
    color: Qt.rgba(0, 0, 0, 0.5)
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:overview"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea {
      anchors.fill: parent
      onClicked: root.open = false
    }

    Item {
      id: keys
      focus: true
      Keys.onPressed: ev => {
        if (ev.key === Qt.Key_Escape) {
          root.open = false
        } else if (ev.text && /\S/.test(ev.text) && !(ev.modifiers & (Qt.ControlModifier
                                                                      | Qt.AltModifier
                                                                      | Qt.MetaModifier))) {
          root.open = false
          root.searchRequested(ev.text)
        } else {
          return
        }
        ev.accepted = true
      }
    }
    onVisibleChanged: if (visible)
                        keys.forceActiveFocus()

    Grid {
      id: grid
      anchors.centerIn: parent
      columns: Math.min(root.workspaces.length, Math.max(1, Math.floor((win.width - 80) / (
                                                                         root.cardWidth + 16))))
      spacing: 16

      Repeater {
        id: cards
        model: root.workspaces

        delegate: Rectangle {
          id: card
          required property var modelData
          readonly property bool current: root.monitor?.activeWorkspace?.id === modelData.id
          readonly property bool dropTarget: drag.active && drag.overId === modelData.id
          width: root.cardWidth
          height: root.monH * root.scale
          radius: 14
          clip: true
          color: Qt.alpha(Colors.md3.surfaceContainer, 0.9)
          border.width: current || dropTarget ? 2 : 1
          border.color: dropTarget ? Colors.md3.tertiary : current ? Colors.md3.primary : Qt.alpha(
                                                                       Colors.md3.outlineVariant,
                                                                       0.6)

          MouseArea {
            anchors.fill: parent
            onClicked: root.focusWorkspace(card.modelData.id)
          }

          Text {
            anchors.centerIn: parent
            text: card.modelData.name
            color: Qt.alpha(Colors.md3.onSurface, 0.25)
            font.pixelSize: 48
            font.weight: Font.Bold
          }

          Repeater {
            model: card.modelData.ws ? card.modelData.ws.toplevels : []

            delegate: Item {
              id: tile
              required property var modelData
              readonly property var ipc: modelData.lastIpcObject
              readonly property var at: ipc.at ?? [0, 0]
              readonly property var size: ipc.size ?? [0, 0]
              x: (at[0] - (root.monitor?.x ?? 0)) * root.scale
              y: (at[1] - (root.monitor?.y ?? 0)) * root.scale
              width: Math.max(size[0] * root.scale, 24)
              height: Math.max(size[1] * root.scale, 16)
              z: ipc.floating ? 2 : 1
              opacity: drag.active && drag.window === modelData ? 0.3 : 1

              Rectangle {
                anchors.fill: parent
                radius: 8
                color: Colors.md3.surfaceContainerHigh
                border.width: tileMa.containsMouse ? 2 : 1
                border.color: tileMa.containsMouse ? Colors.md3.primary : Qt.alpha(
                                                       Colors.md3.outline, 0.5)
                clip: true

                ScreencopyView {
                  anchors.fill: parent
                  anchors.margins: 1
                  captureSource: root.open ? tile.modelData.wayland : null
                  live: true
                  constraintSize: Qt.size(width, height)
                }

                Image {
                  anchors.centerIn: parent
                  width: Math.min(parent.width, parent.height) * 0.35
                  height: width
                  source: Quickshell.iconPath(DesktopEntries.heuristicLookup(tile.ipc.class ?? "")
                                              ?.icon ?? "", true)
                  sourceSize: Qt.size(96, 96)
                  opacity: 0.85
                  visible: source != ""
                }
              }

              MouseArea {
                id: tileMa
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                property point pressPos

                onPressed: m => pressPos = Qt.point(m.x, m.y)
                onPositionChanged: m => {
                  if (!pressed || (m.buttons & Qt.LeftButton) === 0)
                    return
                  const p = mapToItem(grid, m.x, m.y)
                  if (!drag.active && Math.hypot(m.x - pressPos.x, m.y - pressPos.y) > 6)
                    drag.start(tile.modelData, tile.width, tile.height)
                  if (drag.active)
                    drag.moveTo(p)
                }
                onReleased: m => {
                  if (drag.active) {
                    const target = drag.overId
                    const from = card.modelData.id
                    drag.active = false
                    if (target !== -1 && target !== from)
                      root.moveWindow(tile.modelData, target)
                  }
                }
                onClicked: m => {
                  if (m.button === Qt.MiddleButton)
                    tile.modelData.wayland?.close()
                  else
                    root.focusWindow(tile.modelData)
                }
              }
            }
          }
        }
      }
    }

    // drag layer on top of the grid, same coordinates
    Item {
      id: dragLayer
      anchors.fill: grid
      z: 10

      // drag state shared by all tiles
      QtObject {
        id: drag
        property bool active: false
        property var window: null
        property int overId: -1
        function start(w, width, height) {
          window = w
          ghost.width = width
          ghost.height = height
          active = true
        }
        function moveTo(p) {
          ghost.x = p.x - ghost.width / 2
          ghost.y = p.y - ghost.height / 2
          overId = -1
          for (let i = 0; i < cards.count; i++) {
            const c = cards.itemAt(i)
            if (p.x >= c.x && p.x <= c.x + c.width && p.y >= c.y && p.y <= c.y + c.height)
              overId = c.modelData.id
          }
        }
      }

      // the window being dragged
      Rectangle {
        id: ghost
        parent: dragLayer
        visible: drag.active
        z: 10
        radius: 8
        color: Qt.alpha(Colors.md3.primaryContainer, 0.8)
        border.width: 2
        border.color: Colors.md3.primary
        Text {
          anchors.centerIn: parent
          width: parent.width - 8
          horizontalAlignment: Text.AlignHCenter
          elide: Text.ElideRight
          text: drag.window?.title ?? ""
          color: Colors.md3.onPrimaryContainer
          font.pixelSize: 11
        }
      }
    }
  }
}
