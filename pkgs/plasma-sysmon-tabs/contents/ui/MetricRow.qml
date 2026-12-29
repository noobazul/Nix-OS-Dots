import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors

RowLayout {
    id: root

    property string sensorId
    property string label
    property color accent: "#cba6f7"

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    Sensors.Sensor {
        id: sensor
        sensorId: root.sensorId
        updateRateLimit: 1000
    }

    Rectangle {
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 7
        implicitHeight: 7
        Layout.preferredWidth: 7
        Layout.preferredHeight: 7
        radius: 3.5
        color: root.accent
    }

    Text {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        text: root.label
        color: Kirigami.Theme.textColor
        opacity: 0.72
        elide: Text.ElideRight
        font.family: Kirigami.Theme.smallFont.family
        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: sensor.formattedValue || "—"
        color: Kirigami.Theme.textColor
        font.family: Kirigami.Theme.smallFont.family
        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignRight
    }
}
