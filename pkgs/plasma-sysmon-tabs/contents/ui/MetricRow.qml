// Linha de métrica: ponto colorido + rótulo + valor lido de um sensor do
// ksystemstats (usada nas grades de métricas das abas CPU/RAM/GPU).
import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors

RowLayout {
    id: root

    // ID do sensor ksystemstats, texto do rótulo e cor do recurso.
    property string sensorId
    property string label
    property color accent: "#cba6f7"

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    // Sensor dinâmico lido do ksystemstats (atualiza a cada 1s).
    Sensors.Sensor {
        id: sensor
        sensorId: root.sensorId
        updateRateLimit: 1000
    }

    // Ponto colorido indicando o recurso.
    Rectangle {
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 7
        implicitHeight: 7
        Layout.preferredWidth: 7
        Layout.preferredHeight: 7
        radius: 3.5
        color: root.accent
    }

    // Nome da métrica (ocupa o espaço restante e elide se necessário).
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

    // Valor formatado do sensor alinhado à direita.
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
