// Chip de um recurso na barra: pequena barra colorida + rótulo + valor.
import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

RowLayout {
    id: root

    // Texto do rótulo (ex.: "CPU") e valor formatado (ex.: "12%").
    property string label
    property string value
    // Cor de destaque do recurso (barra vertical e detalhes).
    property color accent

    // Espaçamento compacto entre a barrinha, o rótulo e o valor.
    spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)

    // Barrinha vertical colorida identificando o recurso.
    Rectangle {
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 3
        implicitHeight: 14
        Layout.preferredWidth: 3
        Layout.preferredHeight: 14
        radius: 1.5
        color: root.accent
    }

    // Rótulo do recurso (CPU/RAM/GPU) em cor secundária.
    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.label
        color: Kirigami.Theme.textColor
        opacity: 0.72
        font.family: Kirigami.Theme.smallFont.family
        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
    }

    // Valor de uso em negrito para leitura rápida.
    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.value
        color: Kirigami.Theme.textColor
        font.family: Kirigami.Theme.smallFont.family
        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
        font.weight: Font.DemiBold
    }
}
