pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import qs.Services

// Now playing: cover, title, controls and progress, tinted with the cover's main colour
Rectangle {
  id: root

  readonly property var player: {
    const list = Mpris.players.values
    return list.find(p => p.isPlaying) ?? list[0] ?? null
  }
  readonly property string art: player?.trackArtUrl ?? ""
  readonly property color tint: quant.colors.length > 0 ? quant.colors[0] : Colors.shell.accent

  visible: player !== null
  implicitHeight: 96
  radius: 16
  clip: true
  color: Colors.shell.card

  ColorQuantizer {
    id: quant
    source: root.art
    depth: 1                // 2 colours; the first is the most common
    rescaleSize: 64
  }

  // cover colour as a soft gradient over the card
  Rectangle {
    anchors.fill: parent
    radius: parent.radius
    opacity: root.art !== "" ? 0.55 : 0
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop {
        position: 0
        color: Qt.alpha(root.tint, 0.9)
      }
      GradientStop {
        position: 1
        color: Qt.alpha(root.tint, 0.15)
      }
    }
    Behavior on opacity {
      NumberAnimation {
        duration: 200
      }
    }
  }

  // MPRIS only reports position when asked
  Timer {
    interval: 1000
    repeat: true
    running: root.visible && (root.player?.isPlaying ?? false)
    onTriggered: root.player.positionChanged()
  }

  RowLayout {
    anchors.fill: parent
    anchors.margins: 12
    spacing: 12

    Rectangle {
      Layout.preferredWidth: 72
      Layout.preferredHeight: 72
      radius: 12
      clip: true
      color: Qt.alpha(Colors.shell.background, 0.4)

      Image {
        anchors.fill: parent
        source: root.art
        sourceSize: Qt.size(144, 144)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: status === Image.Ready
      }
      Text {
        anchors.centerIn: parent
        visible: root.art === ""
        text: "\uf001"
        color: Colors.shell.textMuted
        font.family: Options.fontFamily
        font.pixelSize: 26
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 2

      Text {
        Layout.fillWidth: true
        text: root.player?.trackTitle || "Unknown track"
        textFormat: Text.PlainText
        color: Colors.shell.text
        font.pixelSize: 14
        font.weight: Font.DemiBold
        elide: Text.ElideRight
      }
      Text {
        Layout.fillWidth: true
        text: root.player?.trackArtist || root.player?.identity || ""
        textFormat: Text.PlainText
        color: Colors.shell.textMuted
        font.pixelSize: 12
        elide: Text.ElideRight
      }

      RowLayout {
        Layout.fillWidth: true
        spacing: 4

        MediaButton {
          icon: "\uf048"
          enabled: root.player?.canGoPrevious ?? false
          onClicked: root.player.previous()
        }
        MediaButton {
          icon: root.player?.isPlaying ? "\uf04c" : "\uf04b"
          enabled: root.player?.canTogglePlaying ?? false
          onClicked: root.player.togglePlaying()
        }
        MediaButton {
          icon: "\uf051"
          enabled: root.player?.canGoNext ?? false
          onClicked: root.player.next()
        }

        // progress
        Rectangle {
          Layout.fillWidth: true
          Layout.leftMargin: 6
          implicitHeight: 4
          radius: 2
          visible: (root.player?.lengthSupported ?? false) && root.player.length > 0
          color: Qt.alpha(Colors.shell.text, 0.2)
          Rectangle {
            width: parent.width * Math.min(1, (root.player?.position ?? 0) / Math.max(1, root.player
                                                                                      ?.length
                                                                                      ?? 1))
            height: parent.height
            radius: 2
            color: Colors.shell.text
          }
        }
      }
    }
  }

  component MediaButton: Rectangle {
    id: btn
    property string icon
    signal clicked
    implicitWidth: 30
    implicitHeight: 30
    radius: 15
    opacity: enabled ? 1 : 0.4
    color: ma.containsMouse ? Qt.alpha(Colors.shell.text, 0.15) : "transparent"
    Text {
      anchors.centerIn: parent
      text: btn.icon
      color: Colors.shell.text
      font.family: Options.fontFamily
      font.pixelSize: 13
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
