// Barra de progresso arredondada usada para uso de CPU/GPU/núcleos/VRAM.
// O preenchimento anima suavemente a largura conforme o valor muda.
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    // Valor de 0 a 100, cor de preenchimento e altura da barra.
    property real value: 0
    property color accent: "#cba6f7"
    property int barHeight: 8

    Layout.fillWidth: true
    Layout.preferredHeight: barHeight
    implicitHeight: barHeight
    height: barHeight
    radius: barHeight / 2
    // Fundo semitransparente da barra (trilho).
    color: Qt.rgba(1, 1, 1, 0.12)

    // Preenchimento colorido proporcional ao valor.
    Rectangle {
        // Calcula a fração limitada entre 0 e 1; mantém largura mínima de um
        // círculo quando o valor é maior que zero.
        width: {
            const fraction = Math.max(0, Math.min(1, root.value / 100));
            return Math.max(root.value > 0 ? root.radius * 2 : 0, root.width * fraction);
        }
        height: parent.height
        radius: parent.radius
        color: root.accent
        visible: root.value > 0

        // Anima a largura por 180ms com desaceleração suave.
        Behavior on width {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }
}
