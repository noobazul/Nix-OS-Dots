// Ponto de entrada do plasmoid org.efraim.sysmontabs.
// - Exibe um resumo compacto CPU/RAM/GPU na barra (Compact.qml).
// - Ao clicar, abre o popup com abas detalhadas (Full.qml).
// Usa os sensores do ksystemstats (org.kde.ksysguard.sensors).
pragma ComponentBehavior: Bound

import QtQuick

import org.kde.plasma.plasmoid
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root

    // Título e ícone exibidos no seletor de widgets do Plasma.
    Plasmoid.title: "Monitor do Sistema"
    Plasmoid.icon: "utilities-system-monitor"
    // Textos do tooltip ao passar o mouse na barra.
    toolTipMainText: "CPU / RAM / GPU"
    toolTipSubText: "Clique para abrir os detalhes por recurso"

    // Valores formatados usados no resumo compacto da barra.
    readonly property string cpuText: cpuUsage.formattedValue || "—"
    readonly property string ramText: ramUsage.formattedValue || "—"
    readonly property string gpuText: gpuUsage.formattedValue || "—"

    // Sensores globais de uso da CPU (todos os núcleos).
    Sensors.Sensor {
        id: cpuUsage
        sensorId: "cpu/all/usage"
        updateRateLimit: 1000
    }
    // Sensor de uso da memória RAM física.
    Sensors.Sensor {
        id: ramUsage
        sensorId: "memory/physical/usedPercent"
        updateRateLimit: 1000
    }
    // Sensor de uso da GPU 0.
    Sensors.Sensor {
        id: gpuUsage
        sensorId: "gpu/gpu0/usage"
        updateRateLimit: 1000
    }

    // Representação compacta mostrada na barra.
    compactRepresentation: Compact {
        plasmoidItem: root
        cpuText: root.cpuText
        ramText: root.ramText
        gpuText: root.gpuText
    }

    // Popup detalhado com abas CPU/RAM/GPU.
    fullRepresentation: Full {}
}
