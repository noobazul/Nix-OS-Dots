{ ... }:

{
  programs.plasma.panels = [
    # Barra superior estilo waybar/Hyprland + Liquid Glass.
    {
      location = "top";
      height = 42;
      floating = true;
      lengthMode = "fill";
      alignment = "center";
      hiding = "none";
      opacity = "translucent";
      widgets = [
        {
          kickoff = {
            icon = "start-here-kde";
            sortAlphabetically = true;
            showActionButtonCaptions = false;
            popupHeight = 560;
            popupWidth = 620;
            settings = {
              General = {
                favoritesPortedToKAstats = false;
                favorites = "applications:org.kde.dolphin.desktop,applications:org.kde.konsole.desktop,applications:brave-browser.desktop,applications:vesktop.desktop,applications:steam.desktop,applications:systemsettings.desktop";
              };
            };
          };
        }
        {
          pager = {
            general = {
              displayedText = "desktopNumber";
              showWindowOutlines = true;
              showApplicationIconsOnWindowOutlines = true;
              navigationWrapsAround = true;
            };
          };
        }
        {
          panelSpacer = {
            expanding = true;
          };
        }
        {
          # Só o ícone + nome da aplicação ativa (ex.: ícone do Firefox + "Firefox").
          applicationTitleBar = {
            layout = {
              elements = [
                "windowIcon"
                "windowTitle"
              ];
              spacingBetweenElements = 6;
              fillFreeSpace = false;
              horizontalAlignment = "center";
              verticalAlignment = "center";
              widgetMargins = 0;
            };
            windowTitle = {
              source = "appName";
              maximumWidth = 260;
              hideEmptyTitle = true;
              undefinedWindowTitle = "Desktop";
              horizontalAlignment = "center";
              verticalAlignment = "center";
              margins = {
                left = 2;
                right = 4;
                top = 0;
                bottom = 0;
              };
              font = {
                bold = true;
                fit = "fixedSize";
                size = 10;
              };
            };
          };
        }
        {
          panelSpacer = {
            expanding = true;
          };
        }
        {
          # Widget próprio com abas detalhadas de CPU/RAM/GPU.
          name = "org.efraim.sysmontabs";
          config = null;
          extraConfig = "";
        }
        {
          plasmusicToolbar = {
            panelIcon = {
              icon = "view-media-track";
              albumCover = {
                useAsIcon = true;
                fallbackToIcon = true;
                radius = 6;
              };
            };
            songText = {
              maximumWidth = 180;
              scrolling = {
                enable = true;
                behavior = "scrollOnHover";
                speed = 3;
              };
            };
            musicControls = {
              showPlaybackControls = true;
              volumeStep = 5;
            };
            settings = {
              General = {
                # Mesmo tamanho visual dos ícones da bandeja (22px).
                panelIconSizeRatio = 0.52;
                panelControlsSizeRatio = 0.52;
                panelBackgroundRadius = 10;
                mediaProgressInPanel = true;
              };
            };
          };
        }
        {
          systemTray = {
            icons = {
              scaleToFit = false;
              spacing = "small";
            };
            items = {
              showAll = false;
              # O plasmamusic-toolbar já cuida da mídia; evita ícone duplicado.
              hidden = [ "org.kde.plasma.mediacontroller" ];
            };
          };
        }
        {
          digitalClock = {
            date = {
              enable = true;
            };
            time = {
              format = "24h";
              showSeconds = "never";
            };
          };
        }
      ];
    }
    # Dock flutuante inferior estilo iOS/macOS Liquid Glass.
    {
      location = "bottom";
      height = 64;
      floating = true;
      lengthMode = "fit";
      alignment = "center";
      hiding = "none";
      opacity = "translucent";
      widgets = [
        {
          iconTasks = {
            iconsOnly = true;
            launchers = [
              "applications:org.kde.dolphin.desktop"
              "applications:org.kde.konsole.desktop"
              "applications:brave-browser.desktop"
              "applications:vesktop.desktop"
              "applications:steam.desktop"
              "applications:systemsettings.desktop"
            ];
            appearance = {
              showTooltips = true;
              highlightWindows = true;
              indicateAudioStreams = true;
              fill = false;
            };
            behavior = {
              grouping.method = "byProgramName";
              sortingMethod = "manually";
              minimizeActiveTaskOnClick = true;
              middleClickAction = "close";
            };
          };
        }
      ];
    }
  ];
}
