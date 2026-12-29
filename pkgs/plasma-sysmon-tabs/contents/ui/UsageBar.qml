import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property real value: 0
    property color accent: "#cba6f7"
    property int barHeight: 8

    Layout.fillWidth: true
    Layout.preferredHeight: barHeight
    implicitHeight: barHeight
    height: barHeight
    radius: barHeight / 2
    color: Qt.rgba(1, 1, 1, 0.12)

    Rectangle {
        width: {
            const fraction = Math.max(0, Math.min(1, root.value / 100));
            return Math.max(root.value > 0 ? root.radius * 2 : 0, root.width * fraction);
        }
        height: parent.height
        radius: parent.radius
        color: root.accent
        visible: root.value > 0

        Behavior on width {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }
}
