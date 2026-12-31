{ ... }:

# Painéis do Plasma gerenciados pelo plasma-manager:
# 1. Barra superior flutuante (42px) estilo waybar/Hyprland com vidro fosco.
# 2. Dock inferior flutuante (64px) estilo macOS/iOS com ícones das tarefas.
{
  programs.plasma.panels = [
    # Barra superior estilo waybar/Hyprland + Liquid Glass.
    {
      # Posição no topo da tela.
      location = "top";
      # Altura da barra em pixels (compacta, estilo waybar).
      height = 42;
      # Flutua com margem/cantos arredondados em vez de colar nas bordas.
      floating = true;
      # Ocupa toda a largura horizontal disponível.
      lengthMode = "fill";
      # Conteúdo centralizado horizontalmente.
      alignment = "center";
      # Nunca esconde automaticamente.
      hiding = "none";
      # Fundo translúcido (deixa o blur/efeito de vidro aparecer).
      opacity = "translucent";
      # Widgets da esquerda para a direita.
      widgets = [
        # Botão/menu iniciador (Kickoff) com favoritos fixos.
        {
          kickoff = {
            # Ícone do botão iniciador.
            icon = "start-here-kde";
            # Lista os aplicativos em ordem alfabética.
            sortAlphabetically = true;
            # Não mostra legendas nos botões de ação (mais compacto).
            showActionButtonCaptions = false;
            # Dimensões do popup do Kickoff.
            popupHeight = 560;
            popupWidth = 620;
            settings = {
              General = {
                # Não migra favoritos antigos do KDE4/KAstats.
                favoritesPortedToKAstats = false;
                # Aplicativos fixados na aba Favoritos.
                favorites = "applications:org.kde.dolphin.desktop,applications:org.kde.konsole.desktop,applications:brave-browser.desktop,applications:vesktop.desktop,applications:steam.desktop,applications:systemsettings.desktop";
              };
            };
          };
        }
        # Pager de áreas de trabalho (mostra número do desktop e contornos das janelas).
        {
          pager = {
            general = {
              # Mostra o número do desktop em vez de miniaturas.
              displayedText = "desktopNumber";
              # Desenha contornos das janelas posicionadas em cada desktop.
              showWindowOutlines = true;
              # Coloca o ícone de cada app dentro do contorno da janela.
              showApplicationIconsOnWindowOutlines = true;
              # Navegação circular entre desktops (5 -> 1).
              navigationWrapsAround = true;
            };
          };
        }
        # Espaçador expansível: empurra o centro para o meio da barra.
        {
          panelSpacer = {
            expanding = true;
          };
        }
        # Centro da barra: apenas ícone + nome da aplicação ativa.
        {
          # Só o ícone + nome da aplicação ativa (ex.: ícone do Firefox + "Firefox").
          applicationTitleBar = {
            layout = {
              # Ordem dos elementos: ícone da janela e depois o título.
              elements = [
                "windowIcon"
                "windowTitle"
              ];
              # Espaço entre ícone e texto.
              spacingBetweenElements = 6;
              # Não estica/ocupa espaço extra além do conteúdo.
              fillFreeSpace = false;
              # Alinhamento centralizado nos dois eixos.
              horizontalAlignment = "center";
              verticalAlignment = "center";
              # Sem margens extras no widget.
              widgetMargins = 0;
            };
            windowTitle = {
              # Usa o nome do aplicativo (ex.: "Firefox") em vez do título do documento.
              source = "appName";
              # Limita a largura máxima do texto para não dominar a barra.
              maximumWidth = 260;
              # Esconde o widget quando não há título (janela minimizada/vazia).
              hideEmptyTitle = true;
              # Texto exibido quando não há janela ativa.
              undefinedWindowTitle = "Desktop";
              horizontalAlignment = "center";
              verticalAlignment = "center";
              # Pequenos ajustes de margem interna do texto.
              margins = {
                left = 2;
                right = 4;
                top = 0;
                bottom = 0;
              };
              font = {
                # Texto em negrito para leitura rápida.
                bold = true;
                # Tamanho fixo (não escala com a largura).
                fit = "fixedSize";
                size = 10;
              };
            };
          };
        }
        # Segundo espaçador expansível: mantém o título no centro exato.
        {
          panelSpacer = {
            expanding = true;
          };
        }
        # Widget próprio com abas detalhadas de CPU/RAM/GPU.
        {
          # Nome do plasmoid instalado por pkgs/plasma-sysmon-tabs.
          name = "org.efraim.sysmontabs";
          # Sem configuração persistida (o widget usa sensores do sistema).
          config = null;
          extraConfig = "";
        }
        # Controles de música na barra (plasmamusic-toolbar).
        {
          plasmusicToolbar = {
            panelIcon = {
              # Ícone padrão quando não há capa do álbum.
              icon = "view-media-track";
              albumCover = {
                # Usa a capa do álbum como ícone do widget.
                useAsIcon = true;
                # Se não houver capa, usa o ícone acima.
                fallbackToIcon = true;
                # Cantos arredondados da capa.
                radius = 6;
              };
            };
            songText = {
              # Largura máxima do nome da música/artista na barra.
              maximumWidth = 180;
              scrolling = {
                # Habilita rolagem do texto quando não cabe.
                enable = true;
                # Rola apenas quando o mouse passa sobre o widget.
                behavior = "scrollOnHover";
                speed = 3;
              };
            };
            musicControls = {
              # Mostra botões de play/pause/anterior/próxima.
              showPlaybackControls = true;
              # Passo do controle de volume (%).
              volumeStep = 5;
            };
            settings = {
              General = {
                # Mesmo tamanho visual dos ícones da bandeja (22px).
                panelIconSizeRatio = 0.52;
                panelControlsSizeRatio = 0.52;
                # Raio do fundo do widget na barra.
                panelBackgroundRadius = 10;
                # Exibe uma barra de progresso discreta da música.
                mediaProgressInPanel = true;
              };
            };
          };
        }
        # Bandeja do sistema (ícones de status/notificações).
        {
          systemTray = {
            icons = {
              # Não redimensiona os ícones (usa o tamanho nativo).
              scaleToFit = false;
              # Espaçamento compacto entre ícones.
              spacing = "small";
            };
            items = {
              # Só mostra o que está ativo; não força todos os itens visíveis.
              showAll = false;
              # O plasmamusic-toolbar já cuida da mídia; evita ícone duplicado.
              hidden = [ "org.kde.plasma.mediacontroller" ];
            };
          };
        }
        # Relógio digital com data e formato 24h.
        {
          digitalClock = {
            date = {
              # Mostra a data ao lado do relógio.
              enable = true;
            };
            time = {
              # Formato de 24 horas.
              format = "24h";
              # Não mostra segundos (menos ruído visual).
              showSeconds = "never";
            };
          };
        }
      ];
    }
    # Dock flutuante inferior estilo iOS/macOS Liquid Glass.
    {
      # Posição na parte inferior da tela.
      location = "bottom";
      # Altura do dock em pixels (maior para ícones grandes).
      height = 64;
      # Flutua sobre o wallpaper com cantos arredondados.
      floating = true;
      # Tamanho ajustado ao conteúdo (não ocupa a largura toda).
      lengthMode = "fit";
      # Centralizado horizontalmente.
      alignment = "center";
      # Nunca esconde automaticamente.
      hiding = "none";
      # Fundo translúcido com blur do KWin.
      opacity = "translucent";
      # Widgets do dock.
      widgets = [
        # Lista de tarefas/ícones fixos e janelas abertas.
        {
          iconTasks = {
            # Mostra somente os ícones dos aplicativos (sem texto).
            iconsOnly = true;
            # Aplicativos fixados no dock.
            launchers = [
              "applications:org.kde.dolphin.desktop"
              "applications:org.kde.konsole.desktop"
              "applications:brave-browser.desktop"
              "applications:vesktop.desktop"
              "applications:steam.desktop"
              "applications:systemsettings.desktop"
            ];
            appearance = {
              # Mostra tooltip com o nome da janela ao passar o mouse.
              showTooltips = true;
              # Destaca janelas abertas no ícone correspondente.
              highlightWindows = true;
              # Mostra indicador de áudio tocando em cada app.
              indicateAudioStreams = true;
              # Sem preenchimento de fundo atrás do ícone.
              fill = false;
            };
            behavior = {
              # Agrupa janelas do mesmo programa em um único ícone.
              grouping.method = "byProgramName";
              # Mantém a ordem manual dos ícones.
              sortingMethod = "manually";
              # Clicar no ícone ativo minimiza/restaura a janela.
              minimizeActiveTaskOnClick = true;
              # Clique do meio fecha a janela.
              middleClickAction = "close";
            };
          };
        }
      ];
    }
  ];
}
