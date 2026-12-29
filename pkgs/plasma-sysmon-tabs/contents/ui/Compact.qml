pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

Item {
    id: root

    required property PlasmoidItem plasmoidItem
    property string cpuText
    property string ramText
    property string gpuText

    Layout.preferredWidth: row.implicitWidth + Kirigami.Units.smallSpacing * 2
    Layout.preferredHeight: Kirigami.Units.iconSizes.small + Kirigami.Units.smallSpacing
    Layout.minimumWidth: Layout.preferredWidth
    Layout.minimumHeight: Layout.preferredHeight
    Layout.fillHeight: true

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing * 1.5

        CompactChip {
            label: "CPU"
            value: root.cpuText || "—"
            accent: "#cba6f7"
        }
        CompactChip {
            label: "RAM"
            value: root.ramText || "—"
            accent: "#89b4fa"
        }
        CompactChip {
            label: "GPU"
            value: root.gpuText || "—"
            accent: "#a6e3a1"
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.plasmoidItem.expanded = !root.plasmoidItem.expanded
    }
}
