{ ... }:

# Padrões do KDE Plasma 6 aplicados pelo plasma-manager:
# - estilo de widgets/ícones e comportamento do workspace
# - KRunner centralizado
# - tela de bloqueio (sem bloqueio automático)
# - efeitos e animações do KWin + 5 desktops
# - regras de janelas que devem ficar flutuantes (fora do tiling)
{
  programs.plasma = {
    # Ativa o gerenciamento declarativo do Plasma pelo plasma-manager.
    enable = true;

    # O wallpaper NÃO é gerenciado pelo plasma-manager: quem escolhe
    # imagem/vídeo nas configurações do Plasma deve permanecer assim
    # após reiniciar o sistema.
    workspace = {
      # Clique único em ícones do desktop abre o arquivo/pasta.
      clickItemTo = "open";
      # Estilo dos widgets/aplicativos Qt (Darkly = vidro/cantos arredondados).
      widgetStyle = "Darkly";
      # Tema de ícones escuro do Papirus.
      iconTheme = "Papirus-Dark";
      # Atraso (ms) antes de mostrar tooltips.
      tooltipDelay = 350;
    };

    # KRunner (lançador com busca) centralizado na tela.
    krunner = {
      position = "center";
      # Digitar na área de trabalho já abre o KRunner.
      activateWhenTypingOnDesktop = true;
      # Mantém histórico de buscas como sugestões.
      historyBehavior = "enableSuggestions";
    };

    # Tela de bloqueio do KScreenLocker.
    kscreenlocker = {
      # Não bloqueia automaticamente (o usuário controla manualmente).
      autoLock = false;
      # Não bloqueia ao voltar do suspend.
      lockOnResume = false;
      # Timeout de bloqueio desativado (0 = nunca).
      timeout = 0;
      appearance = {
        # Sempre mostra o relógio na tela de bloqueio.
        alwaysShowClock = true;
        # Mostra controles de mídia na tela de bloqueio.
        showMediaControls = true;
      };
    };

    kwin = {
      # Remove a borda/decoração de janelas maximizadas (estilo Hyprland).
      borderlessMaximizedWindows = true;
      # Configuração das áreas de trabalho virtuais.
      virtualDesktops = {
        # Nomes dos 5 workspaces (1..5).
        names = [
          "1"
          "2"
          "3"
          "4"
          "5"
        ];
        # Uma única linha de desktops (troca horizontal).
        rows = 1;
      };
      # Padding global entre tiles (o hook kwinTilingPadding detalha por output).
      tiling.padding = 10;

      # Efeitos visuais do KWin.
      effects = {
        # Blur atrás de painéis/popups/janelas translúcidas (efeito vidro).
        blur = {
          enable = true;
          # Intensidade do desfoque.
          strength = 15;
          # Ruído sutil para dar textura de vidro fosco.
          noiseStrength = 1;
        };
        # Mostra dicas de encaixe ao arrastar janelas.
        snapHelper.enable = true;
        # Escurece janelas inativas para dar foco à ativa.
        dimInactive.enable = true;
        # Transparência global desligada (a transparência vem do tema/alpha).
        translucency.enable = false;
        # Animações extras desativadas para um visual mais seco/responsivo.
        wobblyWindows.enable = false;
        cube.enable = false;
        # Troca de desktop com fade suave e navegação circular.
        desktopSwitching = {
          animation = "fade";
          navigationWrapping = true;
        };
        # Animação de abrir/fechar janelas em escala.
        windowOpenClose.animation = "scale";
        # Minimizar com efeito de "squash".
        minimization.animation = "squash";
        # Aviso visual quando um app usa privilégios administrativos.
        dimAdminMode.enable = true;
      };
    };

    # Regras de janelas flutuantes que não devem entrar no tiling do Polonium.
    window-rules = [
      {
        description = "Pavucontrol flutuante";
        # Casa com a classe WM_CLASS exata do pavucontrol.
        match.window-class = {
          value = "pavucontrol";
          type = "exact";
        };
        # Abre sempre flutuando (não é tileada pelo Polonium).
        apply.floating = true;
      }
      {
        description = "Blueman flutuante";
        # Gerenciador de Bluetooth sempre em janela flutuante.
        match.window-class = {
          value = "blueman-manager";
          type = "exact";
        };
        apply.floating = true;
      }
      {
        description = "NetworkManager editor flutuante";
        # Editor de conexões de rede flutuando.
        match.window-class = {
          value = "nm-connection-editor";
          type = "exact";
        };
        apply.floating = true;
      }
      {
        description = "KClock flutuante";
        # Qualquer janela cuja classe contenha "org.kde.kclock" (relógio).
        match.window-class = {
          value = "org.kde.kclock";
          type = "substring";
        };
        apply.floating = true;
      }
      {
        description = "Picture-in-Picture flutuante";
        # Janelas de PiP (vídeos em miniatura) ficam flutuando.
        match.title = {
          value = "Picture-in-Picture";
          type = "substring";
        };
        apply.floating = true;
      }
    ];
  };
}
