pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.Services

// Alt+Tab window switcher with live previews, most recently used first.
// Hyprland sends "next" on every Alt+Tab; releasing Alt switches to the selected window.
Scope {
  id: root

  property bool open: false
  property int index: 0
  property real previewHeight: 180

  // all windows, ordered by focus history (0 = focused now)
  readonly property var windows: Hyprland.toplevels.values.filter(t => t.wayland).slice().sort((a,
                                                                                                b) => (a.lastIpcObject.focusHistoryID
                                                                                                      ?? 99) - (
                                   b.lastIpcObject.focusHistoryID ?? 99))

  // preview aspect ratio of a window, clamped so very wide or tall windows stay readable
  function ratioOf(t) {
    const size = t.lastIpcObject.size
    return size ? Math.max(0.5, Math.min(2.2, size[0] / Math.max(1, size[1]))) : 1.6
  }
  readonly property real totalWidth: windows.reduce((sum, t) => sum + previewHeight * ratioOf(t) + 12,
  0) + 12 * Math.max(0, windows.length - 1)

  function step(d) {
    if (!open) {
      Hyprland.refreshToplevels()
      index = windows.length > 1 ? 1 : 0
      open = true
      return
    }
    if (windows.length > 0)
      index = (index + d + windows.length) % windows.length
  }

  function commit() {
    if (!open)
      return
    const t = windows[index]
    open = false
    if (t)
      Hyprland.dispatch('hl.dsp.focus({ window = "address:0x' + t.address + '" })')
  }

  IpcHandler {
    target: "switcher"
    function next(): void {
      root.step(1)
    }
    function prev(): void {
      root.step(-1)
    }
    function commit(): void {
      root.commit()
    }
    function cancel(): void {
      root.open = false
    }
  }

  PanelWindow {
    id: win
    visible: root.open
    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
            ?? Quickshell.screens[0]
    color: "transparent"
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:switcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Alt is still held when the switcher opens; its release arrives here
    Item {
      id: keys
      focus: true
      Keys.onReleased: ev => {
        if (ev.key === Qt.Key_Alt || ev.key === Qt.Key_AltGr || ev.key === Qt.Key_Meta)
          root.commit()
      }
      Keys.onPressed: ev => {
        const shift = (ev.modifiers & Qt.ShiftModifier) !== 0
        if (ev.key === Qt.Key_Escape)
          root.open = false
        else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter)
          root.commit()
        else if (ev.key === Qt.Key_Backtab || (ev.key === Qt.Key_Tab && shift) || ev.key
                 === Qt.Key_Left)
          root.step(-1)
        else if (ev.key === Qt.Key_Tab || ev.key === Qt.Key_Right)
          root.step(1)
        else
          return
        ev.accepted = true
      }
    }
    onVisibleChanged: if (visible)
                        keys.forceActiveFocus()

    MouseArea {
      anchors.fill: parent
      onClicked: root.open = false
    }

    Rectangle {
      anchors.centerIn: parent
      width: Math.min(root.totalWidth + 32, win.width - 80)
      height: row.implicitHeight + 32
      radius: 22
      color: Qt.alpha(Colors.md3.surfaceContainerHigh, 0.95)
      border.width: 1
      border.color: Qt.alpha(Colors.md3.outlineVariant, 0.7)

      ListView {
        id: row
        anchors.fill: parent
        anchors.margins: 16
        orientation: ListView.Horizontal
        spacing: 12
        clip: true
        implicitHeight: root.previewHeight + 34
        model: root.windows
        currentIndex: root.index
        highlightMoveDuration: 0
        onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

        delegate: Rectangle {
          id: entry
          required property var modelData
          required property int index
          readonly property var ipc: modelData.lastIpcObject
          readonly property real ratio: ipc.size ? Math.max(0.5, Math.min(2.2, ipc.size[0]
                                                                          / Math.max(1,
                                                                                     ipc.size[1]))) :
                                                   1.6
          readonly property bool selected: index === root.index

          width: root.previewHeight * ratio + 12
          height: root.previewHeight + 34
          radius: 14
          color: selected ? Colors.md3.primaryContainer : entryMa.containsMouse
                            ? Colors.md3.surfaceContainerHighest : "transparent"

          Rectangle {
            id: frame
            x: 6
            y: 6
            width: parent.width - 12
            height: root.previewHeight
            radius: 10
            clip: true
            color: Colors.md3.surfaceContainer

            ScreencopyView {
              anchors.fill: parent
              captureSource: root.open ? entry.modelData.wayland : null
              live: true
              constraintSize: Qt.size(width, height)
            }
          }

          RowLayout {
            anchors {
              left: parent.left
              right: parent.right
              top: frame.bottom
              margins: 6
              topMargin: 4
            }
            spacing: 6

            Image {
              Layout.preferredWidth: 18
              Layout.preferredHeight: 18
              source: Quickshell.iconPath(DesktopEntries.heuristicLookup(entry.ipc.class ?? "")
                                          ?.icon ?? "", true)
              sourceSize: Qt.size(36, 36)
            }
            Text {
              Layout.fillWidth: true
              text: entry.modelData.title
              textFormat: Text.PlainText
              elide: Text.ElideRight
              color: entry.selected ? Colors.md3.onPrimaryContainer : Colors.md3.onSurface
              font.pixelSize: 12
            }
          }

          MouseArea {
            id: entryMa
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
              root.index = entry.index
              root.commit()
            }
          }
        }
      }
    }
  }
}
