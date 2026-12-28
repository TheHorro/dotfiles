pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.Services

// One result: optional group heading above, then icon (or glyph), name and subtitle
Item {
  id: item
  required property var modelData
  required property int index
  readonly property bool current: ListView.isCurrentItem
  required property string iconSource
  property string fontFamily
  property real fontPt: 12
  signal hovered(point pos)
  signal activated

  width: ListView.view.width
  height: (heading.visible ? heading.height : 0) + row.height

  Text {
    id: heading
    visible: item.modelData.header === true
    height: 26
    leftPadding: 12
    verticalAlignment: Text.AlignBottom
    bottomPadding: 4
    text: item.modelData.group
    color: Colors.md3.primary
    font.family: item.fontFamily
    font.pointSize: item.fontPt - 3
    font.weight: Font.DemiBold
  }

  Rectangle {
    id: row
    y: heading.visible ? heading.height : 0
    width: parent.width
    height: 52
    radius: 12
    color: item.current ? Colors.md3.primaryContainer : "transparent"

    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: 12
      anchors.rightMargin: 12
      spacing: 12

      Item {
        Layout.preferredWidth: 32
        Layout.preferredHeight: 32

        Image {
          id: appIcon
          anchors.fill: parent
          visible: item.iconSource !== "" && status !== Image.Error
          source: item.iconSource
          sourceSize: Qt.size(64, 64)
          fillMode: Image.PreserveAspectFit
          asynchronous: true
        }
        Text {
          anchors.centerIn: parent
          visible: !appIcon.visible
          text: item.modelData.glyph
          color: item.current ? Colors.md3.onPrimaryContainer : Colors.md3.onSurfaceVariant
          font.family: item.modelData.provider === "emoji" ? "" : item.fontFamily
          font.pixelSize: item.modelData.provider === "emoji" ? 24 : 20
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        Text {
          Layout.fillWidth: true
          text: item.modelData.name
          textFormat: Text.PlainText
          color: item.current ? Colors.md3.onPrimaryContainer : Colors.md3.onSurface
          font.family: item.fontFamily
          font.pointSize: item.fontPt
          elide: Text.ElideRight
        }
        Text {
          Layout.fillWidth: true
          visible: text !== ""
          text: item.modelData.sub
          textFormat: Text.PlainText
          color: item.current ? Qt.alpha(Colors.md3.onPrimaryContainer, 0.75) : Colors.md3.onSurfaceVariant
          font.family: item.fontFamily
          font.pointSize: item.fontPt - 3
          elide: Text.ElideRight
        }
      }
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onPositionChanged: m => item.hovered(mapToItem(null, m.x, m.y))
      onClicked: item.activated()
    }
  }
}
