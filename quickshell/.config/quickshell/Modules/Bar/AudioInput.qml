import QtQuick
import Quickshell
import Quickshell.Io
import qs.Services

// Microphone: icon plus a live level meter. Click mutes, right-click opens pavucontrol,
// scrolling changes the input volume.
Item {
  id: root

  property int bars: 6
  property int barWidth: 3
  property int barSpacing: 2
  property int meterHeight: Options.iconSize

  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  readonly property bool metering: !AudioState.micMuted && AudioState.source !== null
  property real level: 0

  // Quickshell's PwNodePeakMonitor reads only zeros on interfaces with AUX channels
  // (like the SSL 2+), so measure with pw-record instead: prints the linear peak ~30x/s
  readonly property string meterScript: `
import array, subprocess, sys
p = subprocess.Popen(["pw-record", "--raw", "--rate", "16000", "--channels", "1", "--format", "s16",
                      "-P", "node.name=quickshell-mic-meter", "-"],
                     stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
try:
    while (d := p.stdout.read(1066)):
        a = array.array("h", d[: len(d) // 2 * 2])
        print(f"{max(map(abs, a), default=0) / 32768:.4f}", flush=True)
except (KeyboardInterrupt, BrokenPipeError):
    pass
finally:
    p.terminate()
`

  Process {
    running: root.metering
    command: ["python3", "-c", root.meterScript]
    stdout: SplitParser {
      onRead: line => {
        // perceptual scale: -45 dB (room noise) .. 0 dB mapped to 0 .. 1
        const db = 20 * Math.log10(Math.max(parseFloat(line) || 0, 1e-6))
        const target = Math.max(0, Math.min(1, (db + 45) / 45))
        // fast attack, slow release, so speech looks steady instead of flickering
        root.level = target > root.level ? target : root.level * 0.8 + target * 0.2
      }
    }
  }
  onMeteringChanged: if (!metering)
                       level = 0

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 6

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: AudioState.micIcon(AudioState.micMuted)
      color: AudioState.micMuted ? Colors.shell.textDisabled : Colors.shell.textMuted
      font.family: Options.fontFamily
      font.pixelSize: Options.iconSize
    }

    Row {
      anchors.verticalCenter: parent.verticalCenter
      spacing: root.barSpacing

      Repeater {
        model: root.bars
        delegate: Rectangle {
          required property int index
          readonly property real threshold: (index + 0.5) / root.bars
          readonly property bool lit: root.metering && root.level >= threshold
          anchors.bottom: parent.bottom
          width: root.barWidth
          height: Math.round(root.meterHeight * (0.35 + 0.65 * (index + 1) / root.bars))
          radius: 1
          color: !lit ? Qt.alpha(Colors.shell.textMuted, 0.25) : index >= root.bars - 1
                        ? Colors.shell.danger : index >= root.bars - 2 ? Colors.shell.warning :
                                                                         Colors.shell.accent
          Behavior on color {
            ColorAnimation {
              duration: 60
            }
          }
        }
      }
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor

    onClicked: mouse => {
      if (mouse.button === Qt.RightButton)
        Quickshell.execDetached(["pavucontrol", "-t", "4"])
      else
        AudioState.toggleSourceMute()
    }

    onWheel: wheel => AudioState.stepSource(wheel.angleDelta.y > 0 ? "up" : "down")
  }
}
