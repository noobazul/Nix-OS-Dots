/*
 * Pílula de ação para um pacote do nixpkgs (copia comando/nome, não instala).
 */
import QtQuick
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import "../code/colorType.js" as ColorType

Rectangle {
    id: chip

    property string label: ""
    property color accent: Kirigami.Theme.highlightColor
    property bool isDark: true
    property bool prominent: false
    property real maxWidth: 100000

    signal clicked()

    width: Math.min(implicitWidth, maxWidth)
    radius: 6
    implicitHeight: chipLabel.implicitHeight + 8
    implicitWidth: chipLabel.implicitWidth + 14
    color: chipMouse.containsPress || chipMouse.containsMouse
        ? ColorType.accentFillBrush(isDark, accent, Kirigami.Theme.backgroundColor, true, true, chipMouse.containsPress)
        : (prominent
           ? ColorType.accentFillBrush(isDark, accent, Kirigami.Theme.backgroundColor, true, false, false)
           : (isDark ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(0, 0, 0, 0.05)))
    border.width: 1
    border.color: chipMouse.containsMouse || prominent
        ? accent
        : (isDark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.1))

    PlasmaComponents3.Label {
        id: chipLabel
        anchors.fill: parent
        anchors.leftMargin: 7
        anchors.rightMargin: 7
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        text: chip.label
        textFormat: Text.PlainText
        elide: Text.ElideMiddle
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: chipMouse.containsMouse || chip.prominent
            ? ColorType.contrastingForeground(chip.accent)
            : Kirigami.Theme.textColor
    }

    MouseArea {
        id: chipMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.clicked()
    }
}
