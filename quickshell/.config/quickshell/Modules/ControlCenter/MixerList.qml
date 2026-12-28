pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import qs.Services

// Per-app volume for every stream that is playing audio
ListView {
  id: root
  required property var streams

  // real output devices; the chooser only appears when there is more than one
  readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)

  // WirePlumber moves the stream when its target.object metadata changes
  function route(stream, sink) {
    Quickshell.execDetached(["pw-metadata", String(stream.id), "target.object", String(
                               sink.properties["object.serial"] ?? sink.name)])
  }

  clip: true
  spacing: 10
  model: root.streams

  delegate: RowLayout {
    id: stream
    required property var modelData
    property bool choosing: false

    // the sink this stream is linked to right now
    PwNodeLinkTracker {
      id: links
      node: stream.modelData
    }
    readonly property var output: links.linkGroups.length > 0 ? links.linkGroups[0].target : null

    width: ListView.view.width
    spacing: 10

    readonly property var props: modelData.properties
    readonly property string appName: props["application.name"] || modelData.nickname
                                      || modelData.name
    readonly property string mediaTitle: {
      const t = props["media.name"] || ""
      return (t === "" || t === "Playback" || t === "AudioStream" || t === appName) ? "" : t
    }

    // try the icon name, binary name and app name, then look it up via the .desktop entry
    readonly property string iconSource: {
      const names = [props["application.icon-name"], props["application.process.binary"], appName,
                     appName.toLowerCase()].filter(n => n)
      for (const name of names) {
        const direct = Quickshell.iconPath(name, true)
        if (direct !== "")
          return direct
        const entry = DesktopEntries.heuristicLookup(name)
        if (entry && entry.icon) {
          const viaEntry = Quickshell.iconPath(entry.icon, true)
          if (viaEntry !== "")
            return viaEntry
        }
      }
      return ""
    }

    // optional: MPRIS cover art (YouTube thumbnail, Tidal album art)
    readonly property var player: Mpris.players.values.find(p => p.identity.toLowerCase().includes(
                                                                   appName.toLowerCase()) || (
                                                                   p.desktopEntry || "").toLowerCase(
                                                                   ).includes(appName.toLowerCase(
                                                                                )))
    readonly property string artUrl: player ? player.trackArtUrl : ""

    Item {
      Layout.preferredWidth: 40
      Layout.preferredHeight: 40
      Layout.alignment: Qt.AlignVCenter

      Image {
        id: appIcon
        anchors.fill: parent
        visible: stream.artUrl === "" && source !== "" && status !== Image.Error
        source: stream.iconSource
        sourceSize: Qt.size(80, 80)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
      }

      Image {
        id: art
        anchors.fill: parent
        visible: stream.artUrl !== "" && status === Image.Ready
        source: stream.artUrl
        sourceSize: Qt.size(80, 80)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
      }

      // fallback glyph
      Text {
        anchors.centerIn: parent
        visible: !appIcon.visible && !art.visible
        text: ""
        color: Colors.shell.textMuted
        font.family: Options.fontFamily
        font.pixelSize: 22
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 2

      RowLayout {
        Layout.fillWidth: true
        spacing: 6

        Text {
          Layout.fillWidth: true
          text: stream.appName + (stream.mediaTitle !== "" ? "  ·  " + stream.mediaTitle : "")
          color: Colors.shell.textMuted
          font.pixelSize: 12
          elide: Text.ElideRight
        }

        // current output; click to choose another
        Rectangle {
          visible: root.sinks.length > 1
          implicitWidth: outLabel.implicitWidth + 16
          implicitHeight: 20
          radius: 10
          color: outMa.containsMouse || stream.choosing ? Colors.shell.cardActive :
                                                          Colors.shell.card

          Text {
            id: outLabel
            anchors.centerIn: parent
            text: "\uf028  " + (stream.output?.description || stream.output?.nickname || "Output")
                  + "  \uf107"

            color: Colors.shell.textMuted
            font.family: Options.fontFamily
            font.pixelSize: 11
          }
          MouseArea {
            id: outMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: stream.choosing = !stream.choosing
          }
        }
      }

      // output chooser
      ColumnLayout {
        Layout.fillWidth: true
        visible: stream.choosing
        spacing: 2

        Repeater {
          model: root.sinks
          delegate: Rectangle {
            id: sinkRow
            required property var modelData
            readonly property bool current: stream.output === modelData
            Layout.fillWidth: true
            implicitHeight: 28
            radius: 8
            color: current ? Colors.shell.cardActive : sinkMa.containsMouse
                             ? Colors.shell.cardHover : "transparent"
            Text {
              anchors.verticalCenter: parent.verticalCenter
              x: 10
              width: parent.width - 20
              text: (sinkRow.current ? "\uf00c  " : "") + (sinkRow.modelData.description
                                                           || sinkRow.modelData.name)
              color: Colors.shell.text
              font.family: Options.fontFamily
              font.pixelSize: 12
              elide: Text.ElideRight
            }
            MouseArea {
              id: sinkMa
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: {
                root.route(stream.modelData, sinkRow.modelData)
                stream.choosing = false
              }
            }
          }
        }
      }

      SliderRow {
        icon: stream.modelData.audio.muted ? "" : ""
        value: stream.modelData.audio.volume
        dimmed: stream.modelData.audio.muted
        onMoved: v => stream.modelData.audio.volume = v
        onIconClicked: stream.modelData.audio.muted = !stream.modelData.audio.muted
      }
    }
  }

  Text {
    anchors.centerIn: parent
    visible: root.streams.length === 0
    text: "No apps playing audio"
    color: Colors.shell.textDisabled
    font.pixelSize: 14
  }
}
