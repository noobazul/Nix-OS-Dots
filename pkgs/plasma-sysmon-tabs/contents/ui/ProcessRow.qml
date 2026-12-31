// Linha de processo nas listas de "maior uso": nome, PID e detalhe
// (ex.: %CPU + memória, ou tipo/VRAM/motores da GPU).
import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

RowLayout {
    id: root

    // Dados do processo fornecidos pelo delegate do Repeater no Full.qml.
    property string name
    property string pid
    property string detail
    // Cor do recurso (CPU, RAM ou GPU).
    property color accent: "#cba6f7"

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    // Barrinha colorida vertical identificando o recurso.
    Rectangle {
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 3
        implicitHeight: 13
        Layout.preferredWidth: 3
        Layout.preferredHeight: 13
        radius: 1.5
        color: root.accent
    }

    // Nome do processo (ocupa o espaço disponível e elide se faltar espaço).
    Text {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        text: root.name
        color: Kirigami.Theme.textColor
        elide: Text.ElideRight
        font.family: Kirigami.Theme.smallFont.family
        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
    }

    // PID do processo em texto discreto (#1234).
    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.pid ? "#" + root.pid : ""
        color: Kirigami.Theme.textColor
        opacity: 0.45
        font.family: Kirigami.Theme.smallFont.family
        font.pixelSize: Math.max(9, Kirigami.Theme.smallFont.pixelSize - 1)
    }

    // Detalhe do processo alinhado à direita (uso/memória/VRAM).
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
