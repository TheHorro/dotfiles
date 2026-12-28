pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.Services
import "Providers"

// One search bar for everything, like end4's illogical-impulse:
//   text      apps, open windows, math (qalc), then "run" and "web search"
//   ;text     clipboard history        :text   emoji
//   >cmd      commands from PATH       /text   actions (lock, reboot, night light…)
//   ~/ or /   file browser             Ctrl+O on an app: pick a file to open it with
Scope {
  id: root

  property bool open: false
  property string query: ""
  property int maxRows: 8
  property var terminal: ["ghostty", "-e"]
  property string fontFamily: Options.fontFamily
  property real fontPt: 12
  property var pickFor: null          // app waiting for a file (Ctrl+O)
  property point lastMouse: Qt.point(-1, -1)
  property bool userMoved: false      // selection was moved by key or mouse since the last edit

  readonly property string home: Quickshell.env("HOME")
  property var history: ({})
  property string userPath: ""

  readonly property var prefixes: [
    { prefix: ";", label: "Clipboard" },
    { prefix: ":", label: "Emoji" },
    { prefix: ">", label: "Commands" },
    { prefix: "/", label: "Actions" },
    { prefix: "~/", label: "Files" }
  ]

  // ---------- sources ----------
  AppsProvider { id: apps; launcher: root }
  WindowsProvider { id: windows; launcher: root }
  MathProvider { id: math; launcher: root }
  ClipboardProvider { id: clipboard; launcher: root }
  EmojiProvider { id: emoji; launcher: root }
  RunProvider { id: run; launcher: root }
  FilesProvider { id: files; launcher: root }
  ActionsProvider { id: actions; launcher: root }
  FallbackProvider { id: fallback; launcher: root }

  readonly property var providers: ({ apps, windows, math, clipboard, emoji, run, files, actions, fallback })

  function providerFor(item) {
    return providers[item.provider]
  }

  // Which sources answer, and with what part of the query
  readonly property var route: {
    const q = query
    if (pickFor)
      return { sources: ["files"], text: q === "" ? "~/" : q }
    if (q.startsWith(";"))
      return { sources: ["clipboard"], text: q.slice(1) }
    if (q.startsWith(":"))
      return { sources: ["emoji"], text: q.slice(1) }
    if (q.startsWith(">"))
      return { sources: ["run"], text: q.slice(1) }
    if (q.startsWith("~"))
      return { sources: ["files"], text: q }
    if (q.startsWith("/") && q.indexOf("/", 1) === -1)
      return { sources: ["actions", "files"], text: q, actionText: q.slice(1) }
    if (q.startsWith("/"))
      return { sources: ["files"], text: q }
    return { sources: ["math", "apps", "windows", "fallback"], text: q }
  }

  // Limits per group when several groups are shown together
  readonly property var groupLimits: ({ windows: 4, apps: 30, actions: 8 })

  readonly property var results: {
    history                           // re-rank after a launch
    const r = route
    const multi = r.sources.length > 1 && query !== ""
    const out = []
    for (const id of r.sources) {
      const text = id === "actions" ? r.actionText : r.text
      let list = providers[id].items(text)
      if (multi && groupLimits[id])
        list = list.slice(0, groupLimits[id])
      list = list.slice(0, 400)
      for (let i = 0; i < list.length; i++)
        out.push(Object.assign({}, list[i], { header: multi && i === 0 }))
    }
    return out
  }
  // let slow sources (qalc, ls) start their work outside the results binding
  onRouteChanged: {
    for (const id of route.sources) {
      const p = providers[id]
      if (p.prepare)
        p.prepare(id === "actions" ? route.actionText : route.text)
    }
  }

  // ---------- history ----------
  FileView {
    id: histFile
    path: root.home + "/.local/state/quickshell/launcher-history.json"
    onLoaded: {
      try {
        root.history = JSON.parse(text() || "{}")
      } catch (e) {}
    }
  }
  Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.home + "/.local/state/quickshell"])

  function bump(key) {
    const h = Object.assign({}, history)
    h[key] = (h[key] || 0) + 1
    history = h
    histFile.setText(JSON.stringify(h))
  }

  // ---------- launching ----------
  // the login shell's PATH, so commands from ~/.local/bin etc. are found
  Process {
    running: true
    command: [Quickshell.env("SHELL") || "sh", "-ilc", 'printf "__PATH__%s__END__" "$PATH"']
    stdout: StdioCollector {
      onStreamFinished: {
        const m = text.match(/__PATH__(.*)__END__/)
        if (m)
          root.userPath = m[1]
      }
    }
  }

  function spawn(argv) {
    const p = userPath !== "" ? userPath : Quickshell.env("PATH")
    Quickshell.execDetached(["env", "PATH=" + p].concat(argv))
  }

  // short delay so the launcher is gone before locking/suspending
  property var pendingCmd: []
  function runLater(cmd) {
    pendingCmd = cmd
    laterTimer.restart()
  }
  Timer {
    id: laterTimer
    interval: 150
    onTriggered: Quickshell.execDetached(root.pendingCmd)
  }

  function setQuery(q) {
    query = q
    input.text = q
    input.cursorPosition = q.length
    list.currentIndex = 0
  }

  function activate(item, alt) {
    if (!item)
      return
    if (providerFor(item).activate(item, alt)) {
      open = false
      pickFor = null
    }
  }

  function startPick(item) {
    if (!item || item.provider !== "apps")
      return
    pickFor = item
    setQuery("~/")
  }

  function show(prefix) {
    pickFor = null
    open = true
    setQuery(prefix)
  }

  function toggle() {
    if (open)
      open = false
    else
      show("")
  }

  onOpenChanged: {
    actions.armed = ""
    if (open) {
      clipboard.reload()
      run.reload()
    }
  }
  // late results (qalc, cliphist, ls) should not leave the selection on a lower row
  // (deferred: the list moves its selection itself while inserting rows)
  onResultsChanged: Qt.callLater(() => {
    if (!root.userMoved)
      list.currentIndex = 0
  })
  onQueryChanged: {
    userMoved = false
    list.currentIndex = 0
    actions.armed = ""
  }

  IpcHandler {
    target: "launcher"
    function toggle(): void {
      root.toggle()
    }
    // old mode names still work: drun, run, filebrowser, window, clipboard, emoji
    function openMode(mode: string): void {
      const map = { drun: "", window: "", run: ">", filebrowser: "~/", clipboard: ";", emoji: ":", actions: "/" }
      root.show(map[mode] ?? "")
    }
    function search(text: string): void {
      root.show(text)
    }
    function close(): void {
      root.open = false
    }
  }

  GlobalShortcut {
    name: "launcher"
    description: "Toggle app launcher"
    onPressed: root.toggle()
  }

  function resolveIcon(name) {
    if (!name)
      return ""
    if (name.startsWith("/"))
      return "file://" + name
    let p = Quickshell.iconPath(name, true)
    if (p !== "")
      return p
    p = Quickshell.iconPath(name.toLowerCase(), true)
    if (p !== "")
      return p
    const e = DesktopEntries.heuristicLookup(name)
    if (e && e.icon)
      return e.icon.startsWith("/") ? "file://" + e.icon : Quickshell.iconPath(e.icon, true)
    return ""
  }

  // ---------- window ----------
  PanelWindow {
    id: win

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    visible: root.open || card.opacity > 0.01
    color: Qt.rgba(0, 0, 0, root.open ? 0.35 : 0)
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }
    exclusionMode: ExclusionMode.Ignore

    Behavior on color {
      ColorAnimation {
        duration: 150
      }
    }

    WlrLayershell.namespace: "quickshell:launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onVisibleChanged: if (visible && root.open)
                        input.forceActiveFocus()

    MouseArea {
      anchors.fill: parent
      onClicked: root.open = false
    }

    Rectangle {
      id: card
      anchors.horizontalCenter: parent.horizontalCenter
      y: Math.round(parent.height * 0.18)
      width: 680
      height: col.implicitHeight + 24
      radius: 20
      opacity: root.open ? 1 : 0
      color: Qt.alpha(Colors.md3.surfaceContainerHigh, 0.96)
      border.width: 1
      border.color: Qt.alpha(Colors.md3.outlineVariant, 0.7)

      Behavior on opacity {
        NumberAnimation {
          duration: 150
        }
      }

      MouseArea {
        anchors.fill: parent
      }

      ColumnLayout {
        id: col
        anchors {
          left: parent.left
          right: parent.right
          top: parent.top
          margins: 12
        }
        spacing: 10

        // search bar
        Rectangle {
          Layout.fillWidth: true
          implicitHeight: 52
          radius: 26
          color: Colors.md3.surfaceContainerHighest

          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            spacing: 12

            Text {
              text: root.pickFor ? "\uf07b  Open with " + root.pickFor.name : "\uf002"
              color: Colors.md3.primary
              font.family: root.fontFamily
              font.pointSize: root.fontPt
              font.weight: Font.DemiBold
            }

            TextInput {
              id: input
              Layout.fillWidth: true
              color: Colors.md3.onSurface
              selectionColor: Colors.md3.primary
              selectedTextColor: Colors.md3.onPrimary
              font.family: root.fontFamily
              font.pointSize: root.fontPt
              clip: true
              focus: true

              onTextEdited: root.query = text

              Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: input.text === ""
                text: "Search apps, calculate, or type ; : > / ~ for more"
                color: Colors.md3.onSurfaceVariant
                font: input.font
              }

              Keys.onPressed: ev => {
                const ctrl = (ev.modifiers & Qt.ControlModifier) !== 0
                const shift = (ev.modifiers & Qt.ShiftModifier) !== 0
                const k = ev.key
                const current = list.currentItem ? list.currentItem.modelData : null
                ev.accepted = true

                if (k === Qt.Key_Escape) {
                  if (root.pickFor) {
                    root.pickFor = null
                    root.setQuery("")
                  } else {
                    root.open = false
                  }
                } else if (k === Qt.Key_Down || (ctrl && k === Qt.Key_J) || (!shift && k === Qt.Key_Tab)) {
                  root.userMoved = true
                  list.currentIndex = Math.min(list.currentIndex + 1, list.count - 1)
                } else if (k === Qt.Key_Up || (ctrl && k === Qt.Key_K) || k === Qt.Key_Backtab) {
                  root.userMoved = true
                  list.currentIndex = Math.max(list.currentIndex - 1, 0)
                }
                else if (k === Qt.Key_Return || k === Qt.Key_Enter)
                  root.activate(current, shift)
                else if (ctrl && k === Qt.Key_O)
                  root.startPick(current)
                // Backspace on an empty sub-folder query goes one folder up
                else if (k === Qt.Key_Backspace && text.endsWith("/") && text.length > 1
                         && root.route.sources[0] === "files")
                  root.setQuery(text.slice(0, -1).replace(/[^\/]*$/, ""))
                else
                  ev.accepted = false
              }
            }
          }
        }

        // prefix hints while the bar is empty
        Flow {
          Layout.fillWidth: true
          visible: root.query === "" && !root.pickFor
          spacing: 6

          Repeater {
            model: root.prefixes
            delegate: Rectangle {
              id: chip
              required property var modelData
              width: chipText.implicitWidth + 20
              height: 28
              radius: 14
              color: chipMa.containsMouse ? Colors.md3.secondaryContainer : Colors.md3.surfaceContainerHighest

              Text {
                id: chipText
                anchors.centerIn: parent
                text: chip.modelData.prefix + "  " + chip.modelData.label
                color: Colors.md3.onSurfaceVariant
                font.family: root.fontFamily
                font.pointSize: root.fontPt - 3
              }
              MouseArea {
                id: chipMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                  root.setQuery(chip.modelData.prefix)
                  input.forceActiveFocus()
                }
              }
            }
          }
        }

        ListView {
          id: list
          Layout.fillWidth: true
          Layout.preferredHeight: root.maxRows * 56
          clip: true
          spacing: 4
          currentIndex: 0
          boundsBehavior: Flickable.StopAtBounds
          highlightMoveDuration: 0
          model: ScriptModel {
            values: root.results
          }

          onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

          delegate: LauncherRow {
            fontFamily: root.fontFamily
            fontPt: root.fontPt
            iconSource: root.resolveIcon(modelData.icon)
            // only follow real mouse movement, not rows sliding under a resting pointer
            onHovered: pos => {
              if (pos.x === root.lastMouse.x && pos.y === root.lastMouse.y)
                return
              root.lastMouse = pos
              root.userMoved = true
              list.currentIndex = index
            }
            onActivated: root.activate(modelData, false)
          }

          Text {
            anchors.centerIn: parent
            visible: list.count === 0
            text: root.route.sources[0] === "clipboard" ? "Clipboard is empty" : "No results"
            color: Colors.md3.onSurfaceVariant
            font.family: root.fontFamily
            font.pointSize: root.fontPt
          }
        }
      }
    }
  }
}
