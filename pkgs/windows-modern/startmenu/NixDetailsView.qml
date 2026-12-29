/*
 * Detalhes de um pacote do nixpkgs: metadados e opções NixOS do site
 * search.nixos.org, sem instalar nada. Oferece links e comandos para copiar.
 */
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import "../components"
import "../code/colorType.js" as ColorType

Item {
    id: detailsPanel

    property string attr: ""
    property bool busy: false
    property string statusMessage: ""
    property var details: ({})
    property string siteUrl: ""
    property string githubUrl: ""
    property string copiedLabel: ""

    signal backRequested()
    signal copyRequested(string command, string label)
    signal openUrlRequested(string url)

    readonly property bool isDark: ColorType.isDark(Kirigami.Theme.backgroundColor)
    readonly property color accentColor: ColorType.accentForSurface(
        ColorType.shellAccentSource(Kirigami.Theme.focusColor, Kirigami.Theme.highlightColor),
        Kirigami.Theme.backgroundColor, isDark ? 4.5 : 3)
    readonly property color cardFill: isDark ? Qt.rgba(1, 1, 1, 0.05) : Qt.rgba(1, 1, 1, 0.72)
    readonly property color cardBorder: isDark ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(0, 0, 0, 0.08)
    readonly property var pkg: detailsPanel.details && detailsPanel.details.pkg ? detailsPanel.details.pkg : ({})
    readonly property var options: detailsPanel.details && detailsPanel.details.options ? detailsPanel.details.options : []
    readonly property var modules: detailsPanel.details && detailsPanel.details.modules ? detailsPanel.details.modules : []

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            NixActionChip {
                label: "← Voltar aos resultados"
                accent: detailsPanel.accentColor
                isDark: detailsPanel.isDark
                maxWidth: 240
                onClicked: detailsPanel.backRequested()
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: "Detalhes do pacote"
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: Kirigami.Theme.textColor
                elide: Text.ElideRight
            }

            PlasmaComponents3.BusyIndicator {
                visible: detailsPanel.busy
                running: detailsPanel.busy
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
            }

            PlasmaComponents3.Label {
                visible: detailsPanel.copiedLabel.length > 0
                text: "✓ Copiado: " + detailsPanel.copiedLabel
                font.pixelSize: 11
                font.weight: Font.DemiBold
                color: detailsPanel.accentColor
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            visible: detailsPanel.busy && detailsPanel.pkg.attr === ""
            text: detailsPanel.statusMessage.length > 0
                ? detailsPanel.statusMessage
                : "Carregando detalhes…"
            font.pixelSize: 13
            color: Kirigami.Theme.disabledTextColor
            wrapMode: Text.WordWrap
        }

        Flickable {
            id: detailsScroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: width
            contentHeight: detailsBody.implicitHeight + 12
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick

            PlasmaComponents3.ScrollBar.vertical: StartScrollBar {
                viewportHovered: detailsHover.hovered
                scrolling: detailsScroll.moving
            }
            StartWheelHandler {
                view: detailsScroll
                rowHeight: 40
            }
            HoverHandler { id: detailsHover }

            ColumnLayout {
                id: detailsBody
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 10

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: pkgColumn.implicitHeight + 16
                    radius: 8
                    color: detailsPanel.cardFill
                    border.width: 1
                    border.color: detailsPanel.cardBorder

                    ColumnLayout {
                        id: pkgColumn
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 5

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            PlasmaComponents3.Label {
                                Layout.fillWidth: true
                                text: detailsPanel.pkg.pname || detailsPanel.attr
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                                color: Kirigami.Theme.textColor
                                elide: Text.ElideRight
                            }
                            PlasmaComponents3.Label {
                                visible: text.length > 0
                                text: detailsPanel.pkg.version
                                font.pixelSize: 11
                                color: Kirigami.Theme.disabledTextColor
                            }
                            PlasmaComponents3.Label {
                                text: detailsPanel.attr
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                color: detailsPanel.accentColor
                                elide: Text.ElideMiddle
                                Layout.maximumWidth: 180
                            }
                        }

                        PlasmaComponents3.Label {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: detailsPanel.pkg.description || ""
                            font.pixelSize: 12
                            color: Kirigami.Theme.textColor
                            wrapMode: Text.WordWrap
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 6

                            NixActionChip {
                                label: "Abrir no site do Nix ↗"
                                accent: detailsPanel.accentColor
                                isDark: detailsPanel.isDark
                                prominent: true
                                maxWidth: Math.max(120, detailsScroll.width - 20)
                                onClicked: detailsPanel.openUrlRequested(detailsPanel.siteUrl)
                            }
                            NixActionChip {
                                visible: detailsPanel.githubUrl.length > 0
                                label: "Ver código no GitHub ↗"
                                accent: detailsPanel.accentColor
                                isDark: detailsPanel.isDark
                                maxWidth: Math.max(120, detailsScroll.width - 20)
                                onClicked: detailsPanel.openUrlRequested(detailsPanel.githubUrl)
                            }
                            NixActionChip {
                                label: "nix-shell -p " + detailsPanel.attr
                                accent: detailsPanel.accentColor
                                isDark: detailsPanel.isDark
                                maxWidth: Math.max(120, detailsScroll.width - 20)
                                onClicked: detailsPanel.copyRequested(
                                    "nix-shell -p " + detailsPanel.attr, "nix-shell")
                            }
                            NixActionChip {
                                label: "configuration.nix: pkgs." + detailsPanel.attr
                                accent: detailsPanel.accentColor
                                isDark: detailsPanel.isDark
                                maxWidth: Math.max(120, detailsScroll.width - 20)
                                onClicked: detailsPanel.copyRequested(
                                    "pkgs." + detailsPanel.attr, "configuration.nix")
                            }
                            NixActionChip {
                                label: "nome: " + detailsPanel.attr
                                accent: detailsPanel.accentColor
                                isDark: detailsPanel.isDark
                                maxWidth: Math.max(120, detailsScroll.width - 20)
                                onClicked: detailsPanel.copyRequested(
                                    detailsPanel.attr, "nome do pacote")
                            }
                        }

                        Repeater {
                            model: {
                                const d = detailsPanel.details || {};
                                const rows = [];
                                if (d.homepage && d.homepage.length)
                                    rows.push({ label: "Site", value: d.homepage.join(", "), url: d.homepage[0] });
                                if (d.licenses && d.licenses.length)
                                    rows.push({ label: "Licença", value: d.licenses.join(", "), url: "" });
                                if (d.maintainers && d.maintainers.length)
                                    rows.push({ label: "Mantenedores", value: d.maintainers.join(", "), url: "" });
                                if (d.programs && d.programs.length)
                                    rows.push({ label: "Comandos", value: d.programs.slice(0, 12).join(", "), url: "" });
                                if (d.outputs && d.outputs.length)
                                    rows.push({ label: "Saídas", value: d.outputs.join(", "), url: "" });
                                if (d.position)
                                    rows.push({ label: "Origem", value: d.position, url: detailsPanel.githubUrl });
                                if (d.depcount)
                                    rows.push({ label: "Dependências diretas", value: d.depcount, url: "" });
                                return rows;
                            }
                            delegate: RowLayout {
                                id: metaRow
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: 6

                                PlasmaComponents3.Label {
                                    Layout.preferredWidth: 110
                                    text: metaRow.modelData.label + ":"
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                    color: Kirigami.Theme.disabledTextColor
                                }
                                PlasmaComponents3.Label {
                                    Layout.fillWidth: true
                                    text: metaRow.modelData.value
                                    font.pixelSize: 11
                                    color: metaRow.modelData.url ? detailsPanel.accentColor : Kirigami.Theme.textColor
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 3
                                    elide: Text.ElideRight
                                    MouseArea {
                                        anchors.fill: parent
                                        enabled: !!metaRow.modelData.url
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: detailsPanel.openUrlRequested(metaRow.modelData.url)
                                    }
                                }
                            }
                        }
                    }
                }

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    visible: detailsPanel.options.length > 0
                    text: "Opções NixOS (" + detailsPanel.options.length + ")"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: Kirigami.Theme.textColor
                }

                Flow {
                    Layout.fillWidth: true
                    visible: detailsPanel.modules.length > 0
                    spacing: 6
                    Repeater {
                        model: detailsPanel.modules
                        delegate: NixActionChip {
                            required property string modelData
                            label: "Módulo: " + modelData + " ↗"
                            accent: detailsPanel.accentColor
                            isDark: detailsPanel.isDark
                            maxWidth: Math.max(120, detailsScroll.width - 20)
                            onClicked: {
                                const u = "https://search.nixos.org/options?channel=26.11&query="
                                    + encodeURIComponent(modelData);
                                detailsPanel.openUrlRequested(u);
                            }
                        }
                    }
                }

                Repeater {
                    model: detailsPanel.options

                    delegate: Rectangle {
                        id: optionCard
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        implicitHeight: optionColumn.implicitHeight + 14
                        radius: 8
                        color: detailsPanel.cardFill
                        border.width: 1
                        border.color: detailsPanel.cardBorder

                        ColumnLayout {
                            id: optionColumn
                            anchors.fill: parent
                            anchors.margins: 7
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                PlasmaComponents3.Label {
                                    Layout.fillWidth: true
                                    text: optionCard.modelData.name
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                    color: detailsPanel.accentColor
                                    wrapMode: Text.WordWrap
                                }
                                NixActionChip {
                                    label: "Copiar opção"
                                    accent: detailsPanel.accentColor
                                    isDark: detailsPanel.isDark
                                    maxWidth: 130
                                    onClicked: detailsPanel.copyRequested(
                                        optionCard.modelData.name, "opção NixOS")
                                }
                            }

                            PlasmaComponents3.Label {
                                Layout.fillWidth: true
                                visible: text.length > 0
                                text: "Tipo: " + (optionCard.modelData.type || "")
                                font.pixelSize: 11
                                color: Kirigami.Theme.disabledTextColor
                                wrapMode: Text.WordWrap
                            }
                            PlasmaComponents3.Label {
                                Layout.fillWidth: true
                                visible: text.length > 0
                                text: "Padrão: " + (optionCard.modelData.def || "")
                                font.pixelSize: 11
                                color: Kirigami.Theme.disabledTextColor
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }
                            PlasmaComponents3.Label {
                                Layout.fillWidth: true
                                visible: text.length > 0
                                text: "Exemplo: " + (optionCard.modelData.example || "")
                                font.pixelSize: 11
                                color: Kirigami.Theme.disabledTextColor
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }
                            PlasmaComponents3.Label {
                                Layout.fillWidth: true
                                visible: text.length > 0
                                text: optionCard.modelData.description || ""
                                font.pixelSize: 11
                                color: Kirigami.Theme.textColor
                                wrapMode: Text.WordWrap
                            }
                            NixActionChip {
                                label: "Ver opção no site ↗"
                                accent: detailsPanel.accentColor
                                isDark: detailsPanel.isDark
                                maxWidth: Math.max(120, detailsScroll.width - 20)
                                onClicked: detailsPanel.openUrlRequested(
                                    "https://search.nixos.org/options?channel=26.11&query="
                                    + encodeURIComponent(optionCard.modelData.name)
                                    + "#show=option%3A" + encodeURIComponent(optionCard.modelData.name))
                            }
                        }
                    }
                }

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    visible: !detailsPanel.busy && detailsPanel.options.length === 0
                        && (detailsPanel.details.note || "").length > 0
                    text: detailsPanel.details.note || ""
                    font.pixelSize: 12
                    color: Kirigami.Theme.disabledTextColor
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
