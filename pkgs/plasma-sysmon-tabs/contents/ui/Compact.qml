// Representação compacta do widget na barra superior: mostra três chips
// (CPU, RAM e GPU) com o percentual de uso formatado.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

Item {
    id: root

    // Referência ao PlasmoidItem pai para alternar o estado expandido.
    required property PlasmoidItem plasmoidItem
    // Valores de texto recebidos do main.qml.
    property string cpuText
    property string ramText
    property string gpuText

    // Tamanho do item na barra: largura do conteúdo + espaçamento lateral.
    Layout.preferredWidth: row.implicitWidth + Kirigami.Units.smallSpacing * 2
    Layout.preferredHeight: Kirigami.Units.iconSizes.small + Kirigami.Units.smallSpacing
    Layout.minimumWidth: Layout.preferredWidth
    Layout.minimumHeight: Layout.preferredHeight
    Layout.fillHeight: true

    // Linha com os três chips centralizada verticalmente.
    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing * 1.5

        // Chip de CPU com destaque roxo do tema.
        CompactChip {
            label: "CPU"
            value: root.cpuText || "—"
            accent: "#cba6f7"
        }
        // Chip de RAM com destaque azul do tema.
        CompactChip {
            label: "RAM"
            value: root.ramText || "—"
            accent: "#89b4fa"
        }
        // Chip de GPU com destaque verde do tema.
        CompactChip {
            label: "GPU"
            value: root.gpuText || "—"
            accent: "#a6e3a1"
        }
    }

    // Clique em qualquer parte do widget expande/recolhe o popup.
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.plasmoidItem.expanded = !root.plasmoidItem.expanded
    }
}
