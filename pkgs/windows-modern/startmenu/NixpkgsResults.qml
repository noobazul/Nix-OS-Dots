/*
 * Resultados de pacotes do nixpkgs integrados à pesquisa da barra de tarefas.
 * Não instala nada: apenas oferece os comandos/nomes para copiar.
 */
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import "../code/colorType.js" as ColorType

Item {
    id: nixPanel

    property var results: []
    property bool busy: false
    property string statusMessage: ""
    property string copiedLabel: ""
    property string queryText: ""

    signal copyRequested(string command, string label)
    signal detailsRequested(string attr)
    signal openUrlRequested(string url)

    readonly property bool isDark: ColorType.isDark(Kirigami.Theme.backgroundColor)
    readonly property color accentColor: ColorType.accentForSurface(
        ColorType.shellAccentSource(Kirigami.Theme.focusColor, Kirigami.Theme.highlightColor),
        Kirigami.Theme.backgroundColor, isDark ? 4.5 : 3)
    readonly property color cardFill: isDark ? Qt.rgba(1, 1, 1, 0.05) : Qt.rgba(1, 1, 1, 0.72)
    readonly property color cardBorder: isDark ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(0, 0, 0, 0.08)

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: "Nixpkgs — pesquise e copie o comando (não instala)"
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: Kirigami.Theme.textColor
                elide: Text.ElideRight
            }

            PlasmaComponents3.BusyIndicator {
                visible: nixPanel.busy
                running: nixPanel.busy
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
            }

            PlasmaComponents3.Label {
                visible: nixPanel.copiedLabel.length > 0
                text: "✓ Copiado: " + nixPanel.copiedLabel
                font.pixelSize: 11
                font.weight: Font.DemiBold
                color: nixPanel.accentColor
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            visible: !nixPanel.busy && nixPanel.results.length === 0
            text: nixPanel.statusMessage.length > 0
                ? nixPanel.statusMessage
                : "Digite o nome de um pacote (ex.: nix firefox, nix neovim)"
            font.pixelSize: 13
            color: Kirigami.Theme.disabledTextColor
            wrapMode: Text.WordWrap
        }

        ListView {
            id: resultsList
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: nixPanel.results.length > 0
            clip: true
            model: nixPanel.results
            spacing: Kirigami.Units.smallSpacing
            header: Item { width: 1; height: 1 }
            footer: Item { width: 1; height: 1 }

            delegate: Rectangle {
                id: pkgCard
                required property var modelData
                required property int index
                width: ListView.view.width
                implicitHeight: col.implicitHeight + 16
                radius: 8
                color: nixPanel.cardFill
                border.width: 1
                border.color: nixPanel.cardBorder

                ColumnLayout {
                    id: col
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        PlasmaComponents3.Label {
                            Layout.fillWidth: true
                            text: pkgCard.modelData.pname || pkgCard.modelData.attr
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            color: Kirigami.Theme.textColor
                            elide: Text.ElideRight
                        }
                        PlasmaComponents3.Label {
                            visible: pkgCard.modelData.version
                            text: pkgCard.modelData.version
                            font.pixelSize: 11
                            color: Kirigami.Theme.disabledTextColor
                        }
                        PlasmaComponents3.Label {
                            text: pkgCard.modelData.attr
                            font.pixelSize: 11
                            color: nixPanel.accentColor
                            elide: Text.ElideMiddle
                            Layout.maximumWidth: 180
                        }
                    }

                    PlasmaComponents3.Label {
                        Layout.fillWidth: true
                        visible: pkgCard.modelData.description
                        text: pkgCard.modelData.description
                        font.pixelSize: 11
                        color: Kirigami.Theme.disabledTextColor
                        elide: Text.ElideRight
                        maximumLineCount: 2
                        wrapMode: Text.WordWrap
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 6

                        NixActionChip {
                            label: "Detalhes e opções ↗"
                            accent: nixPanel.accentColor
                            isDark: nixPanel.isDark
                            prominent: true
                            maxWidth: Math.max(120, resultsList.width - 20)
                            onClicked: nixPanel.detailsRequested(pkgCard.modelData.attr)
                        }
                        NixActionChip {
                            label: "Site do Nix ↗"
                            accent: nixPanel.accentColor
                            isDark: nixPanel.isDark
                            maxWidth: Math.max(120, resultsList.width - 20)
                            onClicked: nixPanel.openUrlRequested(
                                "https://search.nixos.org/packages?channel=26.11&query="
                                + encodeURIComponent(pkgCard.modelData.attr)
                                + "#show=" + encodeURIComponent(pkgCard.modelData.attr))
                        }
                        NixActionChip {
                            label: "nix-shell -p " + pkgCard.modelData.attr
                            accent: nixPanel.accentColor
                            isDark: nixPanel.isDark
                            maxWidth: Math.max(120, resultsList.width - 20)
                            onClicked: nixPanel.copyRequested(
                                "nix-shell -p " + pkgCard.modelData.attr, "nix-shell")
                        }
                        NixActionChip {
                            label: "configuration.nix: pkgs." + pkgCard.modelData.attr
                            accent: nixPanel.accentColor
                            isDark: nixPanel.isDark
                            maxWidth: Math.max(120, resultsList.width - 20)
                            onClicked: nixPanel.copyRequested(
                                "pkgs." + pkgCard.modelData.attr, "configuration.nix")
                        }
                        NixActionChip {
                            label: "nome: " + pkgCard.modelData.attr
                            accent: nixPanel.accentColor
                            isDark: nixPanel.isDark
                            maxWidth: Math.max(120, resultsList.width - 20)
                            onClicked: nixPanel.copyRequested(
                                pkgCard.modelData.attr, "nome do pacote")
                        }
                    }
                }
            }
        }
    }
}
