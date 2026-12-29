{ ... }:

{
  programs.plasma = {
    # Atalhos no estilo do Hyprland.
    shortcuts = {
      kwin = {
        "Window Close" = [
          "Meta+Q"
          "Alt+F4"
        ];
        "Window Fullscreen" = [ "Meta+F" ];

        # Foco / mover / redimensionar tiles (Polonium).
        "PoloniumActivateLeft" = [ "Meta+Left" ];
        "PoloniumActivateRight" = [ "Meta+Right" ];
        "PoloniumActivateAbove" = [ "Meta+Up" ];
        "PoloniumActivateBelow" = [ "Meta+Down" ];
        "PoloniumPlaceLeft" = [ "Meta+Shift+Left" ];
        "PoloniumPlaceRight" = [ "Meta+Shift+Right" ];
        "PoloniumPlaceAbove" = [ "Meta+Shift+Up" ];
        "PoloniumPlaceBelow" = [ "Meta+Shift+Down" ];
        "PoloniumResizeLeft" = [ "Meta+Ctrl+Left" ];
        "PoloniumResizeRight" = [ "Meta+Ctrl+Right" ];
        "PoloniumResizeUp" = [ "Meta+Ctrl+Up" ];
        "PoloniumResizeDown" = [ "Meta+Ctrl+Down" ];
        "PoloniumToggleActiveTiling" = [
          "Meta+V"
          "Meta+Shift+Space"
        ];
        "PoloniumToggleAllTiling" = [ "Meta+Alt+T" ];

        # Motores de layout do Polonium (estilo troca rápida de layout).
        "PoloniumSetEngineBTree" = [ "Meta+Alt+1" ];
        "PoloniumSetEngineHalf" = [ "Meta+Alt+2" ];
        "PoloniumSetEngineThreeColumn" = [ "Meta+Alt+3" ];
        "PoloniumSetEnginePillars" = [ "Meta+Alt+4" ];
        "PoloniumSetEnginePager" = [ "Meta+Alt+5" ];
        "PoloniumSetEngineKWin" = [ "Meta+Alt+6" ];

        # Desliga atalhos do KWin que conflitam com o tiling estilo Hyprland.
        "Window Quick Tile Left" = [ ];
        "Window Quick Tile Right" = [ ];
        "Window Quick Tile Top" = [ ];
        "Window Quick Tile Bottom" = [ ];
        "Window Quick Tile Top Left" = [ ];
        "Window Quick Tile Top Right" = [ ];
        "Window Quick Tile Bottom Left" = [ ];
        "Window Quick Tile Bottom Right" = [ ];
        "Switch One Desktop to the Left" = [ ];
        "Switch One Desktop to the Right" = [ ];
        "Switch One Desktop Up" = [ ];
        "Switch One Desktop Down" = [ ];
        "Window One Desktop to the Left" = [ ];
        "Window One Desktop to the Right" = [ ];
        "Window One Desktop Up" = [ ];
        "Window One Desktop Down" = [ ];
        "Window to Next Screen" = [ ];
        "Window to Previous Screen" = [ ];

        # Workspaces 1..5 (igual ao Hyprland).
        "Switch to Desktop 1" = [
          "Meta+1"
          "Ctrl+F1"
        ];
        "Switch to Desktop 2" = [
          "Meta+2"
          "Ctrl+F2"
        ];
        "Switch to Desktop 3" = [
          "Meta+3"
          "Ctrl+F3"
        ];
        "Switch to Desktop 4" = [
          "Meta+4"
          "Ctrl+F4"
        ];
        "Switch to Desktop 5" = [ "Meta+5" ];

        # O KWin consome o Shift ao gerar símbolos como ! @ # $ % no
        # número (layout br/ABNT e também US). O evento chega ao
        # KGlobalAccel como Meta+! etc.; por isso as variantes "Meta+!"
        # são as que realmente disparam. O script hyprlandshortcuts
        # faz o "movetoworkspace": move e troca para o workspace.
        "HyprlandMoveWindowToDesktop1" = [
          "Meta+!"
          "Meta+Shift+1"
        ];
        "HyprlandMoveWindowToDesktop2" = [
          "Meta+@"
          "Meta+Shift+2"
        ];
        "HyprlandMoveWindowToDesktop3" = [
          "Meta+#"
          "Meta+Shift+3"
        ];
        "HyprlandMoveWindowToDesktop4" = [
          "Meta+$"
          "Meta+Shift+4"
        ];
        "HyprlandMoveWindowToDesktop5" = [
          "Meta+%"
          "Meta+Shift+5"
        ];
        # Mover sem seguir: SUPER+CTRL+número usa a ação nativa silenciosa.
        "Window to Desktop 1" = [ "Meta+Ctrl+1" ];
        "Window to Desktop 2" = [ "Meta+Ctrl+2" ];
        "Window to Desktop 3" = [ "Meta+Ctrl+3" ];
        "Window to Desktop 4" = [ "Meta+Ctrl+4" ];
        "Window to Desktop 5" = [ "Meta+Ctrl+5" ];
        "Window to Next Desktop" = [ "Meta+Shift+PgDown" ];
        "Window to Previous Desktop" = [ "Meta+Shift+PgUp" ];
      };

      ksmserver = {
        "Log Out" = [
          "Ctrl+Alt+Del"
          "Meta+Shift+E"
          "Meta+M"
        ];
      };

      # O Spectacle usa Meta+R / Meta+Shift+R para gravar a região.
      # Move a gravação de região para Meta+Alt+Shift+R e libera SUPER+R
      # para o KRunner.
      "services/org.kde.spectacle.desktop" = {
        RecordRegion = [ "Meta+Alt+Shift+R" ];
      };

      # Libera o modificador SUPER: sem lançador no SUPER sozinho e sem
      # atalhos do Plasma que colidiam com SUPER+Q / SUPER+V / SUPER+A.
      plasmashell = {
        "activate application launcher" = [ "Alt+F1" ];
        "manage activities" = [ ];
        "show-on-mouse-pos" = [ ];
        "next activity" = [ ];
        "previous activity" = [ ];
        "activate task manager entry 1" = [ ];
        "activate task manager entry 2" = [ ];
        "activate task manager entry 3" = [ ];
        "activate task manager entry 4" = [ ];
        "activate task manager entry 5" = [ ];
        "activate task manager entry 6" = [ ];
        "activate task manager entry 7" = [ ];
        "activate task manager entry 8" = [ ];
        "activate task manager entry 9" = [ ];
        "activate task manager entry 10" = [ ];
      };
    };

    # Comandos: SUPER+Return abre o terminal e SUPER+R abre o KRunner.
    hotkeys.commands = {
      terminal = {
        name = "Terminal (Konsole)";
        key = "Meta+Return";
        command = "konsole";
        logs.enabled = false;
      };
      launcher = {
        name = "Launcher (KRunner)";
        key = "Meta+R";
        command = "krunner";
        logs.enabled = false;
      };
    };
  };
}
