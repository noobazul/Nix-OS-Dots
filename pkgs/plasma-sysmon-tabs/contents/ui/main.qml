pragma ComponentBehavior: Bound

import QtQuick

import org.kde.plasma.plasmoid
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root

    Plasmoid.title: "Monitor do Sistema"
    Plasmoid.icon: "utilities-system-monitor"
    toolTipMainText: "CPU / RAM / GPU"
    toolTipSubText: "Clique para abrir os detalhes por recurso"

    readonly property string cpuText: cpuUsage.formattedValue || "—"
    readonly property string ramText: ramUsage.formattedValue || "—"
    readonly property string gpuText: gpuUsage.formattedValue || "—"

    Sensors.Sensor {
        id: cpuUsage
        sensorId: "cpu/all/usage"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: ramUsage
        sensorId: "memory/physical/usedPercent"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: gpuUsage
        sensorId: "gpu/gpu0/usage"
        updateRateLimit: 1000
    }

    compactRepresentation: Compact {
        plasmoidItem: root
        cpuText: root.cpuText
        ramText: root.ramText
        gpuText: root.gpuText
    }

    fullRepresentation: Full {}
}
