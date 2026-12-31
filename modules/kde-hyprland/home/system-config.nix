{ lib, pkgs, ... }:

# Aparência e integração do sistema no nível do usuário:
# - converte o esquema HyprlandMocha.colors em kdeglobals com alpha
# - define Plasma style, ícones, cursor, GTK 3/4, tela de bloqueio
# - configura o tema de janelas Darkly (vidro/blur/cantos arredondados)
# - configura o KWin (Darkly, Polonium, script hyprlandshortcuts e ajustes)
let
  # Wallpaper Flow usado na tela de bloqueio (mesmo do SDDM).
  flowWallpaper = "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/Flow/contents/images/5120x2880.jpg";

  # Lê o .colors do tema "Hyprland Mocha" (com canais alpha) e transforma em
  # grupos/keys do kdeglobals, para o plasma-manager escrever o arquivo do
  # usuário diretamente na ativação (sem depender de scripts pós-login).
  colorScheme =
    let
      # Divide o arquivo .colors em linhas.
      lines = lib.splitString "\n" (
        builtins.readFile ../../../pkgs/kde-theme-hyprland/colors/HyprlandMocha.colors
      );
      # Processa uma linha por vez mantendo o grupo atual e o mapa acumulado.
      # Formato KDE: [Grupo] e [Grupo][Subgrupo] viram caminho "Grupo/Subgrupo".
      step =
        state: raw:
        let
          line = lib.strings.trim raw;
        in
        if line == "" || lib.hasPrefix "#" line then
          state
        else if lib.hasPrefix "[" line then
          let
            # Remove os colchetes externos e separa seções compostas por "][".
            inner = lib.removeSuffix "]" (lib.removePrefix "[" line);
            groups = builtins.filter (s: s != "") (lib.splitString "][" inner);
            path = lib.concatStringsSep "/" groups;
          in
          state
          // {
            # Atualiza o grupo atual e garante que ele exista no mapa.
            current = path;
            data = state.data // {
              ${path} = state.data.${path} or { };
            };
          }
        else
          let
            # Linha "Chave=Valor" (mantém "=" extras dentro do valor).
            parts = lib.splitString "=" line;
            key = lib.strings.trim (builtins.head parts);
            value = lib.strings.trim (lib.concatStringsSep "=" (builtins.tail parts));
          in
          if state.current == null then
            state
          else
            state
            // {
              # Insere a chave no grupo atual.
              data = state.data // {
                ${state.current} = state.data.${state.current} // {
                  ${key} = value;
                };
              };
            };
      # Estado inicial: sem grupo atual e mapa vazio.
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
      # Ajustes extras no grupo [General].
      General = (colorScheme.General or { }) // {
        # Não gravar AccentColor: no Plasma 6.8 ele faz o KColorScheme
        # recalcular [Colors:Selection] com alpha 0/1, deixando o texto de
        # arquivos selecionados invisível no Dolphin. A cor de destaque vem
        # do próprio esquema de cores.
        AccentColor = null;
      };
      # Tema de ícones escuro do Papirus.
      Icons = {
        Theme = "Papirus-Dark";
      };
    };

    # Plasma style "hyprland-mocha" (derivado do Darkly com blur-behind).
    plasmarc = {
      Theme.name = "hyprland-mocha";
    };

    # Tema e tamanho do cursor do mouse para todas as aplicações Qt/GTK.
    kcminputrc.Mouse = {
      cursorTheme = "Bibata-Modern-Ice";
      cursorSize = 24;
    };

    # GTK 3/4 (e apps Flatpak via portal KDE) usando adw-gtk3-dark.
    "gtk-3.0/settings.ini".Settings = {
      # Tema GTK escuro com visual semelhante ao Adwaita.
      gtk-theme-name = "adw-gtk3-dark";
      # Ícones Papirus-Dark.
      gtk-icon-theme-name = "Papirus-Dark";
      # Cursor Bibata Modern Ice.
      gtk-cursor-theme-name = "Bibata-Modern-Ice";
      gtk-cursor-theme-size = 24;
      # Prefere variante escura em apps GTK.
      gtk-application-prefer-dark-theme = true;
      # Módulo que recarrega cores GTK quando o esquema do Plasma muda.
      gtk-modules = "colorreload-gtk-module";
    };
    "gtk-4.0/settings.ini".Settings = {
      # GTK 4 não usa gtk-modules; mantém tema, ícones e cursor iguais.
      gtk-theme-name = "adw-gtk3-dark";
      gtk-icon-theme-name = "Papirus-Dark";
      gtk-cursor-theme-name = "Bibata-Modern-Ice";
      gtk-cursor-theme-size = 24;
      gtk-application-prefer-dark-theme = true;
    };

    # Tela de bloqueio com o mesmo visual do wallpaper padrão.
    kscreenlockerrc = {
      # Usa o plugin de imagem do Plasma como papel de parede do greeter.
      Greeter.WallpaperPlugin = "org.kde.image";
      # Imagem Flow exibida na tela de bloqueio.
      "Greeter/Wallpaper/org.kde.image/General".Image = "file://${flowWallpaper}";
    };

    # Darkly: vidro/transparência + blur + cantos bem arredondados.
    darklyrc = {
      # Configurações gerais de sombra e cantos das janelas.
      Common = {
        # Raio dos cantos das janelas.
        CornerRadius = 14;
        # Barra de título fixa (não flutuante) para não quebrar o layout.
        FloatingTitlebar = false;
        # Tamanho e intensidade da sombra ao redor das janelas.
        ShadowSize = 3;
        ShadowStrength = 200;
        ShadowColor = "0,0,0";
      };
      # Decoração de janelas (titlebar).
      Windeco = {
        # Cantos arredondados da decoração e das janelas.
        CornerRadius = 14;
        OtherCornerRadius = -1;
        FloatingTitlebar = false;
        RoundedCorners = true;
        # Esconde a barra de título padrão (estilo Hyprland sem decoração).
        HideTitleBar = true;
        # Aplica blur no fundo transparente da titlebar.
        BlurTransparentTitleBar = true;
        # Sem borda em janelas maximizadas nem separador da titlebar.
        DrawBorderOnMaximizedWindows = false;
        DrawTitleBarSeparator = false;
        # realce/outline para indicar janela ativa.
        DrawHighlight = true;
        OutlineEnabled = true;
        AnimationsEnabled = true;
      };
      # Opacidades das superfícies e animações dos widgets.
      Style = {
        # Opacidade (%) de menus, barras e painéis do Dolphin.
        MenuOpacity = 76;
        MenuBarOpacity = 62;
        ToolBarOpacity = 62;
        TabBarOpacity = 72;
        DolphinSidebarOpacity = 60;
        DolphinViewOpacity = 60;
        # Janelas inativas também translúcidas (não força opacas).
        OpaqueInactiveWindows = false;
        # Animações de transição dos widgets.
        AnimationsEnabled = true;
        AnimationsDuration = 180;
      };
    };

    # Configuração do KWin: decoração, plugins ativos e Polonium.
    kwinrc = {
      # Decoração de janelas usando o Darkly.
      "org.kde.kdecoration2" = {
        library = "org.kde.darkly";
        theme = "Darkly";
      };
      # Scripts/plugins do KWin habilitados.
      Plugins = {
        # Tiling automático estilo Hyprland.
        poloniumEnabled = true;
        # Script próprio de movetoworkspace (kwin-hyprland-shortcuts).
        hyprlandshortcutsEnabled = true;
      };
      # Configurações do script Polonium.
      "Script-polonium" = {
        Borders = 0; # None: o Darkly cuida das bordas/cantos arredondados
        KWinVersion = 1; # 6.7+ (sistema está no 6.8)
        DefaultEngine = 0; # Binary Tree
        BTreeInsertionStyle = 1; # Dwindle (parecido com o padrão do Hyprland)
        # Rotação/inserção do layout Binary Tree desativadas (comportamento Hyprland).
        BTreeRotateLayout = false;
        BTreeSwapInsertSide = false;
        BTreeInsertInActive = false;
        # Sensibilidade ao redimensionar tiles (pixels) e atraso de rebuild (ms).
        TileResizeAmount = 80;
        RebuildDelay = 10;
        # Não fecha popups ao mover tiles e mantém janelas tileadas abaixo.
        TilePopups = false;
        TiledWindowsBelow = true;
        # Política de arrastar janela e ponto de retile (padrão do Polonium).
        WindowDragPolicy = 1;
        DragRetilePoint = 0;
        # Nível de log do script (1 = avisos/erros) e cursor sem warp.
        LogLevel = 1;
        WarpCursor = 0;
        # Não usa DBus saver (economia de recursos) para o tiling.
        UseDBusSaver = false;
        # Classes que o Polonium ignora completamente (janelas do sistema).
        IgnoreWindowClasses = "krunner, yakuake, kded, polkit, plasmashell, xwaylandvideobridge, kwin_wayland";
        # Jogos/launchers não entram no tiling automático.
        UntileWindowClasses = "[Ss]team, [Ss]teamwebhelper, [Ss]team_app_.*, [Hh]eroic.*, [Ll]utris.*, [Nn]et\\.lutris\\.Lutris, [Gg]amescope, [Ww]ine.*, [Ee]pic.*, [Bb]ottles.*, [Pp]rism[Ll]auncher, [Rr]pcs3, [Pp]csx2, [Rr]etro[Aa]rch, [Yy]uzu, [Rr]yujinx, [Cc]emu.*, [Dd]olphin-emu, pavucontrol, blueman-manager, nm-connection-editor, org\\.kde\\.kclock";
      };
    };
  };
}
