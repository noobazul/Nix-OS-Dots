import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

RowLayout {
    id: root

    property string label
    property string value
    property color accent

    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)

    Rectangle {
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 3
        implicitHeight: 14
        Layout.preferredWidth: 3
        Layout.preferredHeight: 14
        radius: 1.5
        color: root.accent
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.label
        color: Kirigami.Theme.textColor
        opacity: 0.72
        font.family: Kirigami.Theme.smallFont.family
        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.value
        color: Kirigami.Theme.textColor
        font.family: Kirigami.Theme.smallFont.family
        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
        font.weight: Font.DemiBold
    }
}
