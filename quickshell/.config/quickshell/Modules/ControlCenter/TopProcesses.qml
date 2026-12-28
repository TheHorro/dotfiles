pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.Services

// The five busiest processes, refreshed every 2 s while the control center is open
Rectangle {
  implicitHeight: list.implicitHeight + 20
  radius: 14
  color: Colors.shell.card

  ColumnLayout {
    id: list
    anchors.fill: parent
    anchors.margins: 10
    spacing: 4

    RowLayout {
      Layout.fillWidth: true

      Text {
        Layout.fillWidth: true
        text: "Process"
        color: Colors.shell.textMuted
        font.pixelSize: 11
      }
      Text {
        Layout.preferredWidth: 52
        horizontalAlignment: Text.AlignRight
        text: "CPU"
        color: Colors.shell.textMuted
        font.pixelSize: 11
      }
      Text {
        Layout.preferredWidth: 52
        horizontalAlignment: Text.AlignRight
        text: "RAM"
        color: Colors.shell.textMuted
        font.pixelSize: 11
      }
    }

    Text {
      visible: SystemStats.topProcs.length === 0
      text: "Collecting data…"
      color: Colors.shell.textDisabled
      font.pixelSize: 13
    }

    Repeater {
      model: SystemStats.topProcs

      delegate: RowLayout {
        id: proc
        required property var modelData
        Layout.fillWidth: true

        Text {
          Layout.fillWidth: true
          text: proc.modelData.name
          elide: Text.ElideRight
          color: Colors.shell.text
          font.pixelSize: 13
        }
        Text {
          Layout.preferredWidth: 52
          horizontalAlignment: Text.AlignRight
          text: proc.modelData.cpu.toFixed(1) + "%"
          color: Colors.shell.text
          font.pixelSize: 13
        }
        Text {
          Layout.preferredWidth: 52
          horizontalAlignment: Text.AlignRight
          text: proc.modelData.mem.toFixed(1) + "%"
          color: Colors.shell.text
          font.pixelSize: 13
        }
      }
    }
  }
}
