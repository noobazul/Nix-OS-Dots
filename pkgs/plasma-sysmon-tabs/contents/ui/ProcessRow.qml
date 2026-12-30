import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

RowLayout {
    id: root

    property string name
    property string pid
    property string detail
    property color accent: "#cba6f7"

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    Rectangle {
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 3
        implicitHeight: 13
        Layout.preferredWidth: 3
        Layout.preferredHeight: 13
        radius: 1.5
        color: root.accent
    }

    Text {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        text: root.name
        color: Kirigami.Theme.textColor
        elide: Text.ElideRight
        font.family: Kirigami.Theme.smallFont.family
        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.pid ? "#" + root.pid : ""
        color: Kirigami.Theme.textColor
        opacity: 0.45
        font.family: Kirigami.Theme.smallFont.family
        font.pixelSize: Math.max(9, Kirigami.Theme.smallFont.pixelSize - 1)
    }

    Text {
        Layout.maximumWidth: 380
        Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
        text: root.detail
        color: Kirigami.Theme.textColor
        opacity: 0.86
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        font.family: Kirigami.Theme.smallFont.family
        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
        font.weight: Font.DemiBold
    }
}
