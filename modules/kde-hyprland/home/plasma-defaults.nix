{ ... }:

{
  programs.plasma = {
    enable = true;

    # O wallpaper NÃO é gerenciado pelo plasma-manager: quem escolhe
    # imagem/vídeo nas configurações do Plasma deve permanecer assim
    # após reiniciar o sistema.
    workspace = {
      clickItemTo = "open";
      widgetStyle = "Darkly";
      iconTheme = "Papirus-Dark";
      tooltipDelay = 350;
    };

    krunner = {
      position = "center";
      activateWhenTypingOnDesktop = true;
      historyBehavior = "enableSuggestions";
    };

    kscreenlocker = {
      autoLock = false;
      lockOnResume = false;
      timeout = 0;
      appearance = {
        alwaysShowClock = true;
        showMediaControls = true;
      };
    };

    kwin = {
      borderlessMaximizedWindows = true;
      virtualDesktops = {
        names = [
          "1"
          "2"
          "3"
          "4"
          "5"
        ];
        rows = 1;
      };
      tiling.padding = 10;

      effects = {
        blur = {
          enable = true;
          strength = 15;
          noiseStrength = 1;
        };
        snapHelper.enable = true;
        dimInactive.enable = true;
        translucency.enable = false;
        wobblyWindows.enable = false;
        cube.enable = false;
        desktopSwitching = {
          animation = "fade";
          navigationWrapping = true;
        };
        windowOpenClose.animation = "scale";
        minimization.animation = "squash";
        dimAdminMode.enable = true;
      };
    };

    # Regras de janelas flutuantes que não devem entrar no tiling do Polonium.
    window-rules = [
      {
        description = "Pavucontrol flutuante";
        match.window-class = {
          value = "pavucontrol";
          type = "exact";
        };
        apply.floating = true;
      }
      {
        description = "Blueman flutuante";
        match.window-class = {
          value = "blueman-manager";
          type = "exact";
        };
        apply.floating = true;
      }
      {
        description = "NetworkManager editor flutuante";
        match.window-class = {
          value = "nm-connection-editor";
          type = "exact";
        };
        apply.floating = true;
      }
      {
        description = "KClock flutuante";
        match.window-class = {
          value = "org.kde.kclock";
          type = "substring";
        };
        apply.floating = true;
      }
      {
        description = "Picture-in-Picture flutuante";
        match.title = {
          value = "Picture-in-Picture";
          type = "substring";
        };
        apply.floating = true;
      }
    ];
  };
}
