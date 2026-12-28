pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.Services

Item {
  id: root

  // Set this from the PanelWindow's screen/modelData.
  required property var screen

  property int buttonSize: Options.workspaceButtonSize
  property int buttonSpacing: 5
  property bool showNumbers: true

  property int buttonWidth: 24
  property int buttonHeight: 18
  property int buttonRadius: 5
  property bool showIcons: true
  property int maxIcons: 4             // per workspace; same app shown once
  property int iconSize: 14
  property var ignoredApps: ["xwaylandvideobridge"]   // invisible helper windows

  readonly property var monitor: Hyprland.monitorFor(root.screen)

  implicitWidth: workspaceRow.implicitWidth
  implicitHeight: workspaceRow.implicitHeight

  Row {
    id: workspaceRow

    anchors.verticalCenter: parent.verticalCenter
    spacing: root.buttonSpacing

    Repeater {
      model: Hyprland.workspaces

      delegate: Rectangle {
        id: wsButton
        required property var modelData

        readonly property var workspace: modelData

        // A workspace belongs to this bar only when it belongs to the
        // Hyprland monitor associated with this PanelWindow's screen.
        readonly property bool occupied: workspace.toplevels && workspace.toplevels.values
                                         && workspace.toplevels.values.length > 0
        readonly property bool onThisMonitor: root.monitor && workspace.monitor === root.monitor
        visible: onThisMonitor

        // one icon per app on this workspace
        readonly property var apps: {
          const seen = []
          for (const t of (workspace.toplevels?.values ?? [])) {
            const id = t.wayland?.appId ?? t.lastIpcObject?.class ?? ""
            if (id && !seen.includes(id) && !root.ignoredApps.includes(id.toLowerCase()))
              seen.push(id)
          }
          return seen.slice(0, root.maxIcons)
        }

        height: root.buttonHeight
        width: Math.max(root.buttonWidth, content.implicitWidth + 12)
        Behavior on width {
          NumberAnimation {
            duration: 120
          }
        }
        radius: root.buttonRadius

        color: {
          if (workspace.urgent)
            return Colors.shell.danger
          if (workspace.focused || (onThisMonitor && workspace.active))
            return Colors.md3.primaryContainer
          return "transparent"
        }
        border {
          width: occupied && !workspace.active ? 2 : 0
          color: Colors.md3.primaryContainer
        }

        Row {
          id: content
          anchors.centerIn: parent
          spacing: 4

          Text {
            visible: root.showNumbers
            anchors.verticalCenter: parent.verticalCenter
            text: workspace.name
            color: Colors.shell.text
            font.pixelSize: Options.textSize
            font.weight: Font.Bold
          }

          Repeater {
            model: root.showIcons ? wsButton.apps : []
            delegate: Image {
              required property string modelData
              anchors.verticalCenter: parent.verticalCenter
              width: root.iconSize
              height: root.iconSize
              sourceSize: Qt.size(root.iconSize * 2, root.iconSize * 2)
              asynchronous: true
              source: {
                const e = DesktopEntries.heuristicLookup(modelData)
                return Quickshell.iconPath(e?.icon ?? modelData, true) || Quickshell.iconPath(
                      modelData.toLowerCase(), true)
              }
              visible: status === Image.Ready
            }
          }
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor

          onClicked: workspace.activate()
        }
      }
    }
  }
}
