pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Polkit
import qs.Services

// Polkit authentication agent: asks for your password when an app needs admin rights
Scope {
  id: root

  PolkitAgent {
    id: agent
  }

  readonly property var flow: agent.flow
  readonly property bool active: agent.isActive && flow !== null

  PanelWindow {
    id: win
    visible: root.active
    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
            ?? Quickshell.screens[0]
    color: Qt.rgba(0, 0, 0, 0.45)
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:polkit"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onVisibleChanged: if (visible) {
                        pwd.text = ""
                        pwd.forceActiveFocus()
                      }

    Rectangle {
      anchors.centerIn: parent
      width: 440
      height: col.implicitHeight + 48
      radius: 24
      color: Colors.md3.surfaceContainerHigh
      border.width: 1
      border.color: Qt.alpha(Colors.md3.outlineVariant, 0.7)

      ColumnLayout {
        id: col
        anchors {
          left: parent.left
          right: parent.right
          top: parent.top
          margins: 24
        }
        spacing: 14

        Text {
          Layout.alignment: Qt.AlignHCenter
          text: "\uf084"
          color: Colors.md3.primary
          font.family: Options.fontFamily
          font.pixelSize: 34
        }
        Text {
          Layout.fillWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: "Authentication required"
          color: Colors.md3.onSurface
          font.pixelSize: 18
          font.weight: Font.DemiBold
        }
        Text {
          Layout.fillWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: root.flow?.message ?? ""
          textFormat: Text.PlainText
          color: Colors.md3.onSurfaceVariant
          font.pixelSize: 13
          wrapMode: Text.Wrap
        }

        Rectangle {
          Layout.fillWidth: true
          implicitHeight: 44
          radius: 22
          color: Colors.md3.surfaceContainerHighest
          border.width: 1
          border.color: root.flow?.supplementaryIsError ? Colors.shell.danger : Colors.md3.primary

          TextInput {
            id: pwd
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            verticalAlignment: TextInput.AlignVCenter
            echoMode: root.flow?.responseVisible ? TextInput.Normal : TextInput.Password
            color: Colors.md3.onSurface
            font.pixelSize: 14
            enabled: root.flow?.isResponseRequired ?? false
            onAccepted: root.submit()
            Keys.onEscapePressed: root.cancel()

            Text {
              anchors.verticalCenter: parent.verticalCenter
              visible: pwd.text === ""
              text: (root.flow?.inputPrompt || "Password").replace(/:\s*$/, "")
              color: Colors.md3.onSurfaceVariant
              font.pixelSize: 14
            }
          }
        }

        Text {
          Layout.fillWidth: true
          visible: text !== ""
          horizontalAlignment: Text.AlignHCenter
          text: root.flow?.supplementaryMessage ?? ""
          color: root.flow?.supplementaryIsError ? Colors.shell.danger : Colors.md3.onSurfaceVariant
          font.pixelSize: 12
          wrapMode: Text.Wrap
        }

        RowLayout {
          Layout.alignment: Qt.AlignRight
          spacing: 8

          DialogButton {
            label: "Cancel"
            onClicked: root.cancel()
          }
          DialogButton {
            label: "Authenticate"
            primary: true
            onClicked: root.submit()
          }
        }
      }
    }
  }

  function submit() {
    if (!flow || !flow.isResponseRequired)
      return
    flow.submit(pwd.text)
    pwd.text = ""
  }

  function cancel() {
    if (flow)
      flow.cancelAuthenticationRequest()
  }

  component DialogButton: Rectangle {
    id: btn
    property string label
    property bool primary: false
    signal clicked
    implicitWidth: lbl.implicitWidth + 32
    implicitHeight: 38
    radius: 19
    color: primary ? Colors.md3.primary : ma.containsMouse ? Colors.md3.surfaceContainerHighest :
                                                             "transparent"

    Text {
      id: lbl
      anchors.centerIn: parent
      text: btn.label
      color: btn.primary ? Colors.md3.onPrimary : Colors.md3.primary
      font.pixelSize: 13
      font.weight: Font.Medium
    }
    MouseArea {
      id: ma
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: btn.clicked()
    }
  }
}
