pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.Services

// CPU, RAM, GPU, disk, network and IP at a glance
Rectangle {
  implicitHeight: statsGrid.implicitHeight + 20
  radius: 14
  color: Colors.shell.card

  GridLayout {
    id: statsGrid
    anchors.fill: parent
    anchors.margins: 10
    columns: 3
    columnSpacing: 8
    rowSpacing: 8

    Repeater {
      model: [{
          label: "CPU",
          value: SystemStats.cpuText + "  " + SystemStats.cpuTempText
        }, {
          label: "RAM",
          value: SystemStats.memText + " / " + SystemStats.memTotalText
        }, {
          label: "GPU",
          value: SystemStats.gpuText + "  " + SystemStats.gpuTempText
        }, {
          label: "Disk",
          value: SystemStats.diskUsedText + " / " + SystemStats.diskTotalText
        }, {
          label: "Down",
          value: SystemStats.downText
        }, {
          label: "Up",
          value: SystemStats.upText
        }, {
          label: "IP",
          value: SystemStats.netIp !== "" ? SystemStats.netIp + "  (" + SystemStats.netName
                                            + ")" : "offline",
          span: 3
        }]

      delegate: ColumnLayout {
        required property var modelData
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.columnSpan: modelData.span ?? 1
        spacing: 0

        Text {
          text: parent.modelData.label
          color: Colors.shell.textMuted
          font.pixelSize: 11
        }
        Text {
          Layout.fillWidth: true
          text: parent.modelData.value
          color: Colors.shell.text
          font.pixelSize: 13
          font.weight: Font.Medium
          elide: Text.ElideRight
        }
      }
    }
  }
}
