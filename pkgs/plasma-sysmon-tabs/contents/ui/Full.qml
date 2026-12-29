pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.extras as PlasmaExtras
import org.kde.ksysguard.sensors as Sensors

PlasmaExtras.Representation {
    id: root

    Layout.minimumWidth: 560
    Layout.preferredWidth: 560
    Layout.minimumHeight: 470
    Layout.preferredHeight: 470
    collapseMarginsHint: true

    readonly property color cpuColor: "#cba6f7"
    readonly property color ramColor: "#89b4fa"
    readonly property color gpuColor: "#a6e3a1"

    readonly property string cpuUsageText: cpuUsage.formattedValue || "—"
    readonly property real cpuUsageValue: cpuUsage.value || 0
    readonly property int cpuCoreCount: Math.max(1, Math.min(32, Math.round(cpuCores.value || 1)))
    readonly property string cpuNameText: cpuName.formattedValue || ""
    readonly property string ramUsageText: ramUsage.formattedValue || "—"
    readonly property real ramUsageValue: ramUsage.value || 0
    readonly property string swapUsageText: swapUsage.formattedValue || "—"
    readonly property real swapUsageValue: swapUsage.value || 0
    readonly property string gpuUsageText: gpuUsage.formattedValue || "—"
    readonly property real gpuUsageValue: gpuUsage.value || 0
    readonly property string gpuVramText: gpuVram.formattedValue || "—"
    readonly property real gpuVramValue: gpuVram.value || 0
    readonly property string gpuNameText: gpuName.formattedValue || ""

    property int currentTab: 0

    Sensors.Sensor {
        id: cpuUsage
        sensorId: "cpu/all/usage"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: cpuCores
        sensorId: "cpu/all/coreCount"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: cpuName
        sensorId: "cpu/all/name"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: ramUsage
        sensorId: "memory/physical/usedPercent"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: swapUsage
        sensorId: "memory/swap/usedPercent"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: gpuUsage
        sensorId: "gpu/gpu0/usage"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: gpuVram
        sensorId: "gpu/gpu0/usedPercent"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: gpuName
        sensorId: "gpu/gpu0/name"
        updateRateLimit: 1000
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.largeSpacing
        anchors.rightMargin: Kirigami.Units.largeSpacing
        anchors.topMargin: Kirigami.Units.largeSpacing
        anchors.bottomMargin: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            Layout.fillWidth: true

            Text {
                text: "Monitor do Sistema"
                color: Kirigami.Theme.textColor
                font.family: Kirigami.Theme.defaultFont.family
                font.pixelSize: Math.round(Kirigami.Units.gridUnit * 1.15)
                font.bold: true
            }

            Item {
                Layout.fillWidth: true
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                text: "Atualiza a cada 1s"
                color: Kirigami.Theme.textColor
                opacity: 0.55
                font.family: Kirigami.Theme.smallFont.family
                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: [
                    {
                        title: "CPU",
                        accent: root.cpuColor
                    },
                    {
                        title: "RAM",
                        accent: root.ramColor
                    },
                    {
                        title: "GPU",
                        accent: root.gpuColor
                    }
                ]

                delegate: Rectangle {
                    id: tab

                    required property var modelData
                    required property int index

                    Layout.fillWidth: true
                    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.9)
                    radius: height / 2
                    color: root.currentTab === index ? Qt.rgba(1, 1, 1, 0.13) : "transparent"
                    border.width: 1
                    border.color: root.currentTab === index ? modelData.accent : Qt.rgba(1, 1, 1, 0.08)

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: Math.round(Kirigami.Units.smallSpacing * 0.75)

                        Rectangle {
                            implicitWidth: 8
                            implicitHeight: 8
                            Layout.preferredWidth: 8
                            Layout.preferredHeight: 8
                            radius: 4
                            color: tab.modelData.accent
                        }

                        Text {
                            text: tab.modelData.title
                            color: Kirigami.Theme.textColor
                            font.family: Kirigami.Theme.defaultFont.family
                            font.pixelSize: Kirigami.Theme.defaultFont.pixelSize
                            font.bold: root.currentTab === tab.index
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.currentTab = tab.index
                    }
                }
            }
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: Kirigami.Units.smallSpacing
            currentIndex: root.currentTab

            // ---------------- CPU ----------------
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Kirigami.Units.smallSpacing

                RowLayout {
                    Layout.fillWidth: true

                    ColumnLayout {
                        spacing: 0

                        Text {
                            text: root.cpuUsageText
                            color: root.cpuColor
                            font.family: Kirigami.Theme.defaultFont.family
                            font.pixelSize: Math.round(Kirigami.Units.gridUnit * 2.5)
                            font.bold: true
                        }

                        Text {
                            text: "Uso total da CPU"
                            color: Kirigami.Theme.textColor
                            opacity: 0.65
                            font.family: Kirigami.Theme.smallFont.family
                            font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        Layout.maximumWidth: 220
                        Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                        text: root.cpuNameText
                        color: Kirigami.Theme.textColor
                        opacity: 0.65
                        horizontalAlignment: Text.AlignRight
                        wrapMode: Text.Wrap
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                    }
                }

                UsageBar {
                    value: root.cpuUsageValue
                    accent: root.cpuColor
                    barHeight: 10
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Kirigami.Units.smallSpacing
                    columns: 2
                    columnSpacing: Kirigami.Units.largeSpacing * 2
                    rowSpacing: Kirigami.Units.smallSpacing

                    MetricRow {
                        sensorId: "cpu/all/user"
                        label: "Usuário"
                        accent: root.cpuColor
                    }
                    MetricRow {
                        sensorId: "cpu/all/system"
                        label: "Sistema"
                        accent: root.cpuColor
                    }
                    MetricRow {
                        sensorId: "cpu/all/wait"
                        label: "Espera (I/O)"
                        accent: root.cpuColor
                    }
                    MetricRow {
                        sensorId: "cpu/all/averageFrequency"
                        label: "Frequência média"
                        accent: root.cpuColor
                    }
                    MetricRow {
                        sensorId: "cpu/all/averageTemperature"
                        label: "Temperatura"
                        accent: root.cpuColor
                    }
                    MetricRow {
                        sensorId: "cpu/all/coreCount"
                        label: "Núcleos"
                        accent: root.cpuColor
                    }
                }

                Text {
                    Layout.topMargin: Kirigami.Units.smallSpacing
                    text: "Uso por núcleo"
                    color: Kirigami.Theme.textColor
                    opacity: 0.8
                    font.family: Kirigami.Theme.smallFont.family
                    font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                    font.bold: true
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 4
                    columnSpacing: Kirigami.Units.largeSpacing
                    rowSpacing: Kirigami.Units.smallSpacing

                    Repeater {
                        model: root.cpuCoreCount

                        delegate: ColumnLayout {
                            id: coreCell

                            required property int index

                            Layout.fillWidth: true
                            spacing: 2

                            Sensors.Sensor {
                                id: coreSensor
                                sensorId: "cpu/cpu" + coreCell.index + "/usage"
                                updateRateLimit: 1000
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                Text {
                                    Layout.fillWidth: true
                                    text: "C" + (coreCell.index + 1)
                                    color: Kirigami.Theme.textColor
                                    opacity: 0.6
                                    font.family: Kirigami.Theme.smallFont.family
                                    font.pixelSize: Math.max(9, Kirigami.Theme.smallFont.pixelSize - 1)
                                }

                                Text {
                                    text: coreSensor.formattedValue || "—"
                                    color: Kirigami.Theme.textColor
                                    opacity: 0.8
                                    font.family: Kirigami.Theme.smallFont.family
                                    font.pixelSize: Math.max(9, Kirigami.Theme.smallFont.pixelSize - 1)
                                }
                            }

                            UsageBar {
                                value: coreSensor.value || 0
                                accent: root.cpuColor
                                barHeight: 5
                            }
                        }
                    }
                }
            }

            // ---------------- RAM ----------------
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Kirigami.Units.smallSpacing

                RowLayout {
                    Layout.fillWidth: true

                    ColumnLayout {
                        spacing: 0

                        Text {
                            text: root.ramUsageText
                            color: root.ramColor
                            font.family: Kirigami.Theme.defaultFont.family
                            font.pixelSize: Math.round(Kirigami.Units.gridUnit * 2.5)
                            font.bold: true
                        }

                        Text {
                            text: "Memória física usada"
                            color: Kirigami.Theme.textColor
                            opacity: 0.65
                            font.family: Kirigami.Theme.smallFont.family
                            font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        }
                    }
                }

                UsageBar {
                    value: root.ramUsageValue
                    accent: root.ramColor
                    barHeight: 10
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Kirigami.Units.smallSpacing
                    columns: 2
                    columnSpacing: Kirigami.Units.largeSpacing * 2
                    rowSpacing: Kirigami.Units.smallSpacing

                    MetricRow {
                        sensorId: "memory/physical/used"
                        label: "Usada"
                        accent: root.ramColor
                    }
                    MetricRow {
                        sensorId: "memory/physical/total"
                        label: "Total"
                        accent: root.ramColor
                    }
                    MetricRow {
                        sensorId: "memory/physical/free"
                        label: "Livre"
                        accent: root.ramColor
                    }
                    MetricRow {
                        sensorId: "memory/physical/cache"
                        label: "Cache"
                        accent: root.ramColor
                    }
                    MetricRow {
                        sensorId: "memory/physical/buffer"
                        label: "Buffer"
                        accent: root.ramColor
                    }
                    MetricRow {
                        sensorId: "memory/physical/applicationPercent"
                        label: "Aplicativos"
                        accent: root.ramColor
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Kirigami.Units.largeSpacing

                    Text {
                        text: "Swap"
                        color: Kirigami.Theme.textColor
                        opacity: 0.8
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        font.bold: true
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: root.swapUsageText
                        color: Kirigami.Theme.textColor
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        font.weight: Font.DemiBold
                    }
                }

                UsageBar {
                    value: root.swapUsageValue
                    accent: root.ramColor
                    barHeight: 8
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: Kirigami.Units.largeSpacing * 2
                    rowSpacing: Kirigami.Units.smallSpacing

                    MetricRow {
                        sensorId: "memory/swap/used"
                        label: "Swap usada"
                        accent: root.ramColor
                    }
                    MetricRow {
                        sensorId: "memory/swap/total"
                        label: "Swap total"
                        accent: root.ramColor
                    }
                }
            }

            // ---------------- GPU ----------------
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Kirigami.Units.smallSpacing

                RowLayout {
                    Layout.fillWidth: true

                    ColumnLayout {
                        spacing: 0

                        Text {
                            text: root.gpuUsageText
                            color: root.gpuColor
                            font.family: Kirigami.Theme.defaultFont.family
                            font.pixelSize: Math.round(Kirigami.Units.gridUnit * 2.5)
                            font.bold: true
                        }

                        Text {
                            text: "Uso da GPU"
                            color: Kirigami.Theme.textColor
                            opacity: 0.65
                            font.family: Kirigami.Theme.smallFont.family
                            font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        Layout.maximumWidth: 230
                        Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                        text: root.gpuNameText
                        color: Kirigami.Theme.textColor
                        opacity: 0.65
                        horizontalAlignment: Text.AlignRight
                        wrapMode: Text.Wrap
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                    }
                }

                UsageBar {
                    value: root.gpuUsageValue
                    accent: root.gpuColor
                    barHeight: 10
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Kirigami.Units.smallSpacing

                    Text {
                        text: "Memória de vídeo (VRAM)"
                        color: Kirigami.Theme.textColor
                        opacity: 0.8
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        font.bold: true
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: root.gpuVramText
                        color: Kirigami.Theme.textColor
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        font.weight: Font.DemiBold
                    }
                }

                UsageBar {
                    value: root.gpuVramValue
                    accent: root.gpuColor
                    barHeight: 8
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Kirigami.Units.smallSpacing
                    columns: 2
                    columnSpacing: Kirigami.Units.largeSpacing * 2
                    rowSpacing: Kirigami.Units.smallSpacing

                    MetricRow {
                        sensorId: "gpu/gpu0/usedVram"
                        label: "VRAM usada"
                        accent: root.gpuColor
                    }
                    MetricRow {
                        sensorId: "gpu/gpu0/totalVram"
                        label: "VRAM total"
                        accent: root.gpuColor
                    }
                    MetricRow {
                        sensorId: "gpu/gpu0/temperature"
                        label: "Temperatura"
                        accent: root.gpuColor
                    }
                    MetricRow {
                        sensorId: "gpu/gpu0/power"
                        label: "Energia"
                        accent: root.gpuColor
                    }
                    MetricRow {
                        sensorId: "gpu/gpu0/coreFrequency"
                        label: "Frequência do núcleo"
                        accent: root.gpuColor
                    }
                    MetricRow {
                        sensorId: "gpu/gpu0/memoryFrequency"
                        label: "Frequência da memória"
                        accent: root.gpuColor
                    }
                }
            }
        }
    }
}
