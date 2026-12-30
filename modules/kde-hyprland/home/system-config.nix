{ lib, pkgs, ... }:

let
  flowWallpaper = "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/Flow/contents/images/5120x2880.jpg";

  # Lê o .colors do tema "Hyprland Mocha" (com canais alpha) e transforma em
  # grupos/keys do kdeglobals, para o plasma-manager escrever o arquivo do
  # usuário diretamente na ativação (sem depender de scripts pós-login).
  colorScheme =
    let
      lines = lib.splitString "\n" (
        builtins.readFile ../../../pkgs/kde-theme-hyprland/colors/HyprlandMocha.colors
      );
      step =
        state: raw:
        let
          line = lib.strings.trim raw;
        in
        if line == "" || lib.hasPrefix "#" line then
          state
        else if lib.hasPrefix "[" line then
          let
            inner = lib.removeSuffix "]" (lib.removePrefix "[" line);
            groups = builtins.filter (s: s != "") (lib.splitString "][" inner);
            path = lib.concatStringsSep "/" groups;
          in
          state
          // {
            current = path;
            data = state.data // {
              ${path} = state.data.${path} or { };
            };
          }
        else
          let
            parts = lib.splitString "=" line;
            key = lib.strings.trim (builtins.head parts);
            value = lib.strings.trim (lib.concatStringsSep "=" (builtins.tail parts));
          in
          if state.current == null then
            state
          else
            state
            // {
              data = state.data // {
                ${state.current} = state.data.${state.current} // {
                  ${key} = value;
                };
              };
            };
      parsed = builtins.foldl' step {
        current = null;
        data = { };
      } lines;
    in
    parsed.data;
in
{
  programs.plasma.configFile = {
    # Cores do tema escritas diretamente no kdeglobals (com alpha),
    # garantindo transparência já no próximo login.
    kdeglobals = colorScheme // {
      General = (colorScheme.General or { }) // {
        # Não gravar AccentColor: no Plasma 6.8 ele faz o KColorScheme
        # recalcular [Colors:Selection] com alpha 0/1, deixando o texto de
        # arquivos selecionados invisível no Dolphin. A cor de destaque vem
        # do próprio esquema de cores.
        AccentColor = null;
      };
      Icons = {
        Theme = "Papirus-Dark";
      };
    };

    plasmarc = {
      Theme.name = "hyprland-mocha";
    };

    kcminputrc.Mouse = {
      cursorTheme = "Bibata-Modern-Ice";
      cursorSize = 24;
    };

    # GTK 3/4 (e apps Flatpak via portal KDE) usando adw-gtk3-dark.
    "gtk-3.0/settings.ini".Settings = {
      gtk-theme-name = "adw-gtk3-dark";
      gtk-icon-theme-name = "Papirus-Dark";
      gtk-cursor-theme-name = "Bibata-Modern-Ice";
      gtk-cursor-theme-size = 24;
      gtk-application-prefer-dark-theme = true;
      gtk-modules = "colorreload-gtk-module";
    };
    "gtk-4.0/settings.ini".Settings = {
      gtk-theme-name = "adw-gtk3-dark";
      gtk-icon-theme-name = "Papirus-Dark";
      gtk-cursor-theme-name = "Bibata-Modern-Ice";
      gtk-cursor-theme-size = 24;
      gtk-application-prefer-dark-theme = true;
    };

    # Tela de bloqueio com o mesmo visual do wallpaper padrão.
    kscreenlockerrc = {
      Greeter.WallpaperPlugin = "org.kde.image";
      "Greeter/Wallpaper/org.kde.image/General".Image = "file://${flowWallpaper}";
    };

    # Darkly: vidro/transparência + blur + cantos bem arredondados.
    darklyrc = {
      Common = {
        CornerRadius = 14;
        FloatingTitlebar = false;
        ShadowSize = 3;
        ShadowStrength = 200;
        ShadowColor = "0,0,0";
      };
      Windeco = {
        CornerRadius = 14;
        OtherCornerRadius = -1;
        FloatingTitlebar = false;
        RoundedCorners = true;
        HideTitleBar = true;
        BlurTransparentTitleBar = true;
        DrawBorderOnMaximizedWindows = false;
        DrawTitleBarSeparator = false;
        DrawHighlight = true;
        OutlineEnabled = true;
        AnimationsEnabled = true;
      };
      Style = {
        MenuOpacity = 76;
        MenuBarOpacity = 62;
        ToolBarOpacity = 62;
        TabBarOpacity = 72;
        DolphinSidebarOpacity = 60;
        DolphinViewOpacity = 60;
        OpaqueInactiveWindows = false;
        AnimationsEnabled = true;
        AnimationsDuration = 180;
      };
    };

    kwinrc = {
      "org.kde.kdecoration2" = {
        library = "org.kde.darkly";
        theme = "Darkly";
      };
      Plugins = {
        poloniumEnabled = true;
        hyprlandshortcutsEnabled = true;
      };
      "Script-polonium" = {
        Borders = 0; # None: o Darkly cuida das bordas/cantos arredondados
        KWinVersion = 1; # 6.7+ (sistema está no 6.8)
        DefaultEngine = 0; # Binary Tree
        BTreeInsertionStyle = 1; # Dwindle (parecido com o padrão do Hyprland)
        BTreeRotateLayout = false;
        BTreeSwapInsertSide = false;
        BTreeInsertInActive = false;
        TileResizeAmount = 80;
        RebuildDelay = 10;
        TilePopups = false;
        TiledWindowsBelow = true;
        WindowDragPolicy = 1;
        DragRetilePoint = 0;
        LogLevel = 1;
        WarpCursor = 0;
        UseDBusSaver = false;
        IgnoreWindowClasses = "krunner, yakuake, kded, polkit, plasmashell, xwaylandvideobridge, kwin_wayland";
        # Jogos/launchers não entram no tiling automático.
        UntileWindowClasses = "[Ss]team, [Ss]teamwebhelper, [Ss]team_app_.*, [Hh]eroic.*, [Ll]utris.*, [Nn]et\\.lutris\\.Lutris, [Gg]amescope, [Ww]ine.*, [Ee]pic.*, [Bb]ottles.*, [Pp]rism[Ll]auncher, [Rr]pcs3, [Pp]csx2, [Rr]etro[Aa]rch, [Yy]uzu, [Rr]yujinx, [Cc]emu.*, [Dd]olphin-emu, pavucontrol, blueman-manager, nm-connection-editor, org\\.kde\\.kclock";
      };
    };
  };
}
