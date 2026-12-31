// Popup detalhado do widget org.efraim.sysmontabs.
// Contém três abas (CPU, RAM e GPU) com métricas ao vivo do ksystemstats,
// lista de processos coletada pelo helper e altura dinâmica conforme a aba.
pragma ComponentBehavior: Bound

// QtQuick (itens básicos), Layouts (Column/Row/Grid/Stack) e Window
// (necessário para redimensionar a janela do popup explicitamente).
import QtQuick
import QtQuick.Layouts
import QtQuick.Window

// Kirigami (unidades/tema), PlasmaExtras (Representation do popup),
// plasma5support (executar o helper) e ksysguard (sensores).
import org.kde.kirigami as Kirigami
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as P5Support
import org.kde.ksysguard.sensors as Sensors

// Raiz do popup: usa a representação padrão do Plasma para manter
// bordas, fundo e comportamento de popup consistentes com o tema.
PlasmaExtras.Representation {
    id: root

    // Largura fixa de 640px para as grades de métricas e listas caberem bem.
    Layout.minimumWidth: 640
    Layout.preferredWidth: 640
    // Calcula a altura ideal do popup conforme a aba ativa: número de
    // linhas de processos, núcleos de CPU (4 por linha) e cabeçalhos.
    // Altura acompanha o conteúdo da aba atual (sem sobrar espaço vazio).
    readonly property int desiredPopupHeight: {
        const cpuRows = Math.max(1, root.cpuProcs.length);
        const ramRows = Math.max(1, root.ramProcs.length);
        const gpuRows = Math.max(1, root.gpuProcs.length);
        const coreRows = Math.max(1, Math.ceil(root.cpuCoreCount / 4));
        if (root.currentTab === 0) {
            return 345 + coreRows * 30 + cpuRows * 19;
        }
        if (root.currentTab === 1) {
            return 330 + ramRows * 19;
        }
        return 300 + gpuRows * 19;
    }
    Layout.minimumHeight: root.desiredPopupHeight
    Layout.preferredHeight: root.desiredPopupHeight
    collapseMarginsHint: true

    // O popup do Plasma não encolhe sozinho ao trocar de aba; ajustamos a
    // janela explicitamente para acompanhar a altura calculada.
    function applyPopupHeight() {
        const win = Window.window;
        if (!win) {
            return;
        }
        const chrome = Math.max(0, win.height - root.height);
        const target = root.desiredPopupHeight + chrome;
        if (Math.abs(win.height - target) > 1) {
            win.height = target;
        }
    }

    onDesiredPopupHeightChanged: Qt.callLater(root.applyPopupHeight)
    Component.onCompleted: Qt.callLater(root.applyPopupHeight)

    // Cores de destaque de cada recurso (paleta Catppuccin Mocha):
    // CPU roxo/mauve, RAM azul e GPU verde.
    readonly property color cpuColor: "#cba6f7"
    readonly property color ramColor: "#89b4fa"
    readonly property color gpuColor: "#a6e3a1"

    // Propriedades reativas ligadas aos sensores globais da CPU:
    // texto formatado, valor numérico, contagem de núcleos e nome do modelo.
    readonly property string cpuUsageText: cpuUsage.formattedValue || "—"
    readonly property real cpuUsageValue: cpuUsage.value || 0
    readonly property int cpuCoreCount: Math.max(1, Math.min(32, Math.round(cpuCores.value || 1)))
    readonly property string cpuNameText: cpuName.formattedValue || ""
    // Propriedades reativas dos sensores de RAM e swap (uso em texto/valor).
    readonly property string ramUsageText: ramUsage.formattedValue || "—"
    readonly property real ramUsageValue: ramUsage.value || 0
    readonly property string swapUsageText: swapUsage.formattedValue || "—"
    readonly property real swapUsageValue: swapUsage.value || 0
    // Propriedades reativas dos sensores da GPU 0 (uso, VRAM e modelo).
    readonly property string gpuUsageText: gpuUsage.formattedValue || "—"
    readonly property real gpuUsageValue: gpuUsage.value || 0
    readonly property string gpuVramText: gpuVram.formattedValue || "—"
    readonly property real gpuVramValue: gpuVram.value || 0
    readonly property string gpuNameText: gpuName.formattedValue || ""

    // Estado da interface: aba selecionada (0=CPU, 1=RAM, 2=GPU),
    // listas de processos de cada recurso e flag de dados já carregados.
    property int currentTab: 0
    property var cpuProcs: []
    property var ramProcs: []
    property var gpuProcs: []
    property bool processDataLoaded: false

    // Converte um valor do nvidia-smi pmon em número; "-" vira -1
    // (indicando métrica indisponível para aquele processo).
    function parseVal(v) {
        if (!v || v === "-") {
            return -1;
        }
        var n = parseFloat(v);
        return isNaN(n) ? -1 : n;
    }

    // Formata memória em MiB/GiB usando vírgula decimal (pt-BR).
    function formatMemory(mib) {
        if (!mib || mib <= 0) {
            return "";
        }
        if (mib >= 1024) {
            return (mib / 1024).toFixed(1).replace(".", ",") + " GiB";
        }
        return Math.round(mib) + " MiB";
    }

    // Monta o texto de detalhe da linha de processo de CPU:
    // percentual de CPU + memória residente (RSS).
    function formatCpuDetail(p) {
        var text = (p.cpu || 0).toFixed(1).replace(".", ",") + "%";
        var memText = formatMemory((p.rss || 0) / 1024);
        if (memText) {
            text += " · " + memText;
        }
        return text;
    }

    // Monta o texto de detalhe da linha de processo de RAM:
    // percentual de memória + memória residente (RSS).
    function formatRamDetail(p) {
        var text = (p.mem || 0).toFixed(1).replace(".", ",") + "%";
        var memText = formatMemory((p.rss || 0) / 1024);
        if (memText) {
            text += " · " + memText;
        }
        return text;
    }

    // Traduz o tipo de contexto do nvidia-smi pmon:
    // C = CUDA/Compute, C+G = CUDA+Gráficos, G = Gráficos.
    function gpuTypeLabel(type) {
        if (type === "C") {
            return "CUDA/Compute";
        }
        if (type === "C+G") {
            return "CUDA + Gráficos";
        }
        if (type === "G") {
            return "Gráficos";
        }
        return type || "";
    }

    // Monta o detalhe do processo de GPU com tipo de contexto, VRAM e os
    // mecanismos ativos (SM, MEM, ENC, DEC, JPG, OFA) acima de zero.
    function formatGpuDetail(g) {
        var parts = [];
        var typeLabel = gpuTypeLabel(g.type);
        if (typeLabel) {
            parts.push(typeLabel);
        }
        var memText = formatMemory(g.memory);
        if (memText) {
            parts.push("VRAM " + memText);
        }
        if (g.sm > 0) {
            parts.push("SM " + g.sm + "%");
        }
        if (g.mem > 0) {
            parts.push("MEM " + g.mem + "%");
        }
        if (g.enc > 0) {
            parts.push("ENC " + g.enc + "%");
        }
        if (g.dec > 0) {
            parts.push("DEC " + g.dec + "%");
        }
        if (g.jpg > 0) {
            parts.push("JPG " + g.jpg + "%");
        }
        if (g.ofa > 0) {
            parts.push("OFA " + g.ofa + "%");
        }
        return parts.join(" · ");
    }

    // Faz o parse da saída do helper (seções @@CPU, @@RAM, @@GPU e @@GPUMEM),
    // cruza pmon + memória por PID, filtra processos relevantes e ordena.
    function parseProcessData(output) {
        var cpu = [];
        var ram = [];
        var gpu = [];
        var gpuMem = [];
        var section = "";
        var lines = output.split("\n");
        var i;
        var line;
        var parts;
        var name;

        // Percorre a saída do helper identificando o marcador de seção atual.
        for (i = 0; i < lines.length; i++) {
            line = lines[i].trim();
            if (line.length === 0) {
                continue;
            }
            if (line === "@@CPU") {
                section = "cpu";
                continue;
            }
            if (line === "@@RAM") {
                section = "ram";
                continue;
            }
            if (line === "@@GPU") {
                section = "gpu";
                continue;
            }
            if (line === "@@GPUMEM") {
                section = "gpumem";
                continue;
            }

            if (section === "cpu") {
                // Linha do ps: pid comm %cpu rss (comm pode conter espaços).
                // Ignora o próprio ps/sh/helper para não aparecer na lista.
                parts = line.split(/\s+/);
                if (parts.length < 4) {
                    continue;
                }
                name = parts.slice(1, parts.length - 2).join(" ");
                if (name === "ps" || name === "sh" || name.indexOf("plasma-sysmon") === 0 || name.indexOf("nvidia-smi") === 0) {
                    continue;
                }
                cpu.push({
                    pid: parts[0],
                    name: name,
                    cpu: parseFloat(parts[parts.length - 2]) || 0,
                    rss: parseInt(parts[parts.length - 1], 10) || 0
                });
            } else if (section === "ram") {
                // Linha do ps: pid comm %mem rss (mesmo formato da seção CPU).
                parts = line.split(/\s+/);
                if (parts.length < 4) {
                    continue;
                }
                name = parts.slice(1, parts.length - 2).join(" ");
                if (name === "ps" || name === "sh" || name.indexOf("plasma-sysmon") === 0 || name.indexOf("nvidia-smi") === 0) {
                    continue;
                }
                ram.push({
                    pid: parts[0],
                    name: name,
                    mem: parseFloat(parts[parts.length - 2]) || 0,
                    rss: parseInt(parts[parts.length - 1], 10) || 0
                });
            } else if (section === "gpu") {
                if (line.charAt(0) === "#") {
                    continue;
                }
                parts = line.split(/\s+/);
                if (parts.length < 10) {
                    continue;
                }
                // Cada linha do pmon tem 9 colunas fixas + comando (que pode
                // ter espaços); as métricas são parsed com parseVal().
                // pmon: gpu pid type sm mem enc dec jpg ofa command...

                gpu.push({
                    pid: parts[1],
                    type: parts[2],
                    sm: parseVal(parts[3]),
                    mem: parseVal(parts[4]),
                    enc: parseVal(parts[5]),
                    dec: parseVal(parts[6]),
                    jpg: parseVal(parts[7]),
                    ofa: parseVal(parts[8]),
                    name: parts.slice(9).join(" "),
                    memory: 0
                });
            // Seção @@GPUMEM: "pid|nome|memoria_mib" vinda de --query-compute-apps.
            } else if (section === "gpumem") {
                parts = line.split("|");
                if (parts.length < 3) {
                    continue;
                }
                gpuMem.push({ pid: parts[0], name: parts[1], memory: parseFloat(parts[2]) || 0 });
            }
        }

        // Junta os dados de VRAM (GPUMEM) com as métricas do pmon pelo PID.
        var byPid = {};
        for (i = 0; i < gpu.length; i++) {
            byPid[gpu[i].pid] = gpu[i];
        }
        for (i = 0; i < gpuMem.length; i++) {
            const gm = gpuMem[i];
            if (byPid[gm.pid]) {
                byPid[gm.pid].memory = gm.memory;
                if (byPid[gm.pid].name.indexOf("renderD") >= 0 || byPid[gm.pid].name.indexOf("--") >= 0) {
                    byPid[gm.pid].name = gm.name;
                }
            } else {
                gpu.push({
                    pid: gm.pid,
                    type: "C",
                    sm: -1,
                    mem: -1,
                    enc: -1,
                    dec: -1,
                    jpg: -1,
                    ofa: -1,
                    name: gm.name,
                    memory: gm.memory
                });
            }
        }

        // Calcula um score de atividade por processo e mantém só quem está
        // realmente usando GPU (score > 0) ou ocupando VRAM (> 0).
        var filteredGpu = [];
        for (i = 0; i < gpu.length; i++) {
            const item = gpu[i];
            item.score = Math.max(0, item.sm) + Math.max(0, item.mem)
                + Math.max(0, item.enc) + Math.max(0, item.dec)
                + Math.max(0, item.jpg) + Math.max(0, item.ofa);
            if (item.score > 0 || item.memory > 0) {
                filteredGpu.push(item);
            }
        }
        filteredGpu.sort(function(a, b) {
            if ((b.score > 0) !== (a.score > 0)) {
                return b.score > 0 ? 1 : -1;
            }
            if (b.score !== a.score) {
                return b.score - a.score;
            }
            return (b.memory || 0) - (a.memory || 0);
        });

        // Limita as listas (7 processos de CPU/RAM e 6 de GPU) e marca carga.
        root.cpuProcs = cpu.slice(0, 7);
        root.ramProcs = ram.slice(0, 7);
        root.gpuProcs = filteredGpu.slice(0, 6);
        root.processDataLoaded = true;
    }

    // Sensor de uso total da CPU (todos os núcleos).
    Sensors.Sensor {
        id: cpuUsage
        sensorId: "cpu/all/usage"
        updateRateLimit: 1000
    }
    // Sensor com o número de núcleos lógicos da CPU.
    Sensors.Sensor {
        id: cpuCores
        sensorId: "cpu/all/coreCount"
        updateRateLimit: 1000
    }
    // Sensor com o nome/modelo do processador.
    Sensors.Sensor {
        id: cpuName
        sensorId: "cpu/all/name"
        updateRateLimit: 1000
    }
    // Sensor de percentual de uso da memória física.
    Sensors.Sensor {
        id: ramUsage
        sensorId: "memory/physical/usedPercent"
        updateRateLimit: 1000
    }
    // Sensor de percentual de uso da swap.
    Sensors.Sensor {
        id: swapUsage
        sensorId: "memory/swap/usedPercent"
        updateRateLimit: 1000
    }
    // Sensor de percentual de uso da GPU 0.
    Sensors.Sensor {
        id: gpuUsage
        sensorId: "gpu/gpu0/usage"
        updateRateLimit: 1000
    }
    // Sensor de percentual de uso da VRAM da GPU 0.
    Sensors.Sensor {
        id: gpuVram
        sensorId: "gpu/gpu0/usedPercent"
        updateRateLimit: 1000
    }
    // Sensor com o nome/modelo da GPU 0.
    Sensors.Sensor {
        id: gpuName
        sensorId: "gpu/gpu0/name"
        updateRateLimit: 1000
    }

    // Executa o helper externo `plasma-sysmon-tabs-helper` e recebe stdout.
    P5Support.DataSource {
        id: processSource
        engine: "executable"
        connectedSources: []
        property bool running: false

        // Ao terminar o comando, desconecta a fonte e faz o parse se saiu ok.
        onNewData: function(source, data) {
            processSource.running = false;
            processSource.disconnectSource(source);
            if (data["exit code"] === 0) {
                root.parseProcessData(data["stdout"] || "");
            }
        }

        // Evita execuções concorrentes do helper e inicia uma nova coleta.
        function refresh() {
            if (processSource.running) {
                return;
            }
            processSource.running = true;
            connectSource("plasma-sysmon-tabs-helper");
        }
    }

    // Atualiza os processos a cada 2,5s somente enquanto o popup está visível.
    Timer {
        interval: 2500
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: processSource.refresh()
    }

    // Conteúdo principal do popup: cabeçalho, abas e a página da aba ativa.
    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.largeSpacing
        anchors.rightMargin: Kirigami.Units.largeSpacing
        anchors.topMargin: Kirigami.Units.largeSpacing
        anchors.bottomMargin: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.smallSpacing

        // Cabeçalho: título à esquerda e indicador de atualização à direita.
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

        // Abas CPU/RAM/GPU: botões arredondados com ponto colorido; o clique
        // altera currentTab e o StackLayout abaixo troca de página.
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

        // Pilha de páginas: índice sincronizado com currentTab.
        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: Kirigami.Units.smallSpacing
            currentIndex: root.currentTab

            // Aba CPU: uso total, métricas, uso por núcleo e top processos.
            // ---------------- CPU ----------------
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Kirigami.Units.smallSpacing

                // Cabeçalho da CPU: percentual grande + rótulo e modelo à direita.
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

                // Grade 2x3 com métricas detalhadas da CPU (user/system/wait,
                // frequência, temperatura e número de núcleos).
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

                // Título da seção de barras individuais por núcleo.
                Text {
                    Layout.topMargin: Kirigami.Units.smallSpacing
                    text: "Uso por núcleo"
                    color: Kirigami.Theme.textColor
                    opacity: 0.8
                    font.family: Kirigami.Theme.smallFont.family
                    font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                    font.bold: true
                }

                // Grade de 4 colunas com um sensor e uma mini-barra por núcleo.
                GridLayout {
                    Layout.fillWidth: true
                    columns: 4
                    columnSpacing: Kirigami.Units.largeSpacing
                    rowSpacing: Kirigami.Units.smallSpacing

                    // Cria uma célula para cada núcleo lógico (C1..Cn).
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

                // Título e indicador de atualização da lista de processos de CPU.
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Kirigami.Units.smallSpacing

                    Text {
                        text: "Processos com maior uso de CPU"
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
                        text: "atualiza a cada 2,5s"
                        color: Kirigami.Theme.textColor
                        opacity: 0.45
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Math.max(9, Kirigami.Theme.smallFont.pixelSize - 1)
                    }
                }

                // Lista dos 7 processos com maior uso de CPU (nome, PID, CPU/RSS).
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Repeater {
                        model: root.cpuProcs

                        delegate: ProcessRow {
                            required property var modelData

                            name: modelData.name
                            pid: modelData.pid
                            detail: root.formatCpuDetail(modelData)
                            accent: root.cpuColor
                        }
                    }

                    Text {
                        visible: root.cpuProcs.length === 0
                        text: root.processDataLoaded ? "Sem dados de processos" : "Carregando processos…"
                        color: Kirigami.Theme.textColor
                        opacity: 0.55
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                    }
                }
            }

            // Aba RAM: uso físico, métricas, swap e top processos.
            // ---------------- RAM ----------------
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Kirigami.Units.smallSpacing

                // Cabeçalho da RAM: percentual grande e rótulo de memória usada.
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

                // Grade 2x3 com métricas da RAM física (usada, total, livre,
                // cache, buffer e percentual de aplicativos).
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

                // Seção de swap: título + percentual e barra de uso.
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

                // Valores absolutos de swap usada e total.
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

                // Título e indicador de atualização da lista de processos de RAM.
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Kirigami.Units.smallSpacing

                    Text {
                        text: "Processos com maior uso de RAM"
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
                        text: "atualiza a cada 2,5s"
                        color: Kirigami.Theme.textColor
                        opacity: 0.45
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Math.max(9, Kirigami.Theme.smallFont.pixelSize - 1)
                    }
                }

                // Lista dos 7 processos com maior uso de RAM (nome, PID, RAM/RSS).
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Repeater {
                        model: root.ramProcs

                        delegate: ProcessRow {
                            required property var modelData

                            name: modelData.name
                            pid: modelData.pid
                            detail: root.formatRamDetail(modelData)
                            accent: root.ramColor
                        }
                    }

                    Text {
                        visible: root.ramProcs.length === 0
                        text: root.processDataLoaded ? "Sem dados de processos" : "Carregando processos…"
                        color: Kirigami.Theme.textColor
                        opacity: 0.55
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                    }
                }
            }

            // Aba GPU: uso, VRAM, métricas e processos usando a placa.
            // ---------------- GPU ----------------
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Kirigami.Units.smallSpacing

                // Cabeçalho da GPU: percentual grande + rótulo e modelo à direita.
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

                // Seção de VRAM: título + percentual e barra de uso.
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

                // Grade 2x3 com métricas da GPU (VRAM, temperatura, energia,
                // frequências do núcleo e da memória).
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

                // Título da lista de processos da GPU e legenda de tipos/mecanismos.
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Kirigami.Units.smallSpacing

                    Text {
                        text: "Processos usando GPU"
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
                        text: "CUDA/Compute · ENC/DEC = vídeo"
                        color: Kirigami.Theme.textColor
                        opacity: 0.45
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Math.max(9, Kirigami.Theme.smallFont.pixelSize - 1)
                    }
                }

                // Lista dos até 6 processos com atividade na GPU (CUDA/gráficos,
                // VRAM e percentuais de SM/MEM/ENC/DEC/JPG/OFA).
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Repeater {
                        model: root.gpuProcs

                        delegate: ProcessRow {
                            required property var modelData

                            name: modelData.name
                            pid: modelData.pid
                            detail: root.formatGpuDetail(modelData)
                            accent: root.gpuColor
                        }
                    }

                    Text {
                        visible: root.gpuProcs.length === 0
                        text: root.processDataLoaded ? "Nenhum processo usando GPU no momento" : "Carregando processos…"
                        color: Kirigami.Theme.textColor
                        opacity: 0.55
                        font.family: Kirigami.Theme.smallFont.family
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                    }
                }
            }
        }
    }
}
