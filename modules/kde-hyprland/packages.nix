{ pkgs, ... }:

# Pacotes do desktop KDE estilo Hyprland instalados globalmente.
# Os quatro pacotes locais abaixo são construídos diretamente deste flake
# (callPackage aponta para a pasta pkgs/ do repositório).
let
  # Tema Hyprland Mocha: esquema de cores com alpha, Plasma style e global theme.
  theme = pkgs.callPackage ../../pkgs/kde-theme-hyprland { };
  # Script KWin que move a janela ativa e troca para o workspace (movetoworkspace).
  kwinHyprlandShortcuts = pkgs.callPackage ../../pkgs/kwin-hyprland-shortcuts { };
  # Helper que captura o desktop via KWin ScreenShot2 para extrair cores de vídeos.
  screenshotHelper = pkgs.callPackage ../../pkgs/kde-material-you-colors-screenshot-helper { };
  # Daemon/hook que transforma as cores Material You em tema do Plasma/GTK/Vesktop.
  dynamicTheme = pkgs.callPackage ../../pkgs/kde-dynamic-theme {
    kde-material-you-colors-screenshot-helper = screenshotHelper;
  };
  # Plugin de wallpaper em vídeo (Smart Video Wallpaper Reborn).
  videoWallpaper = pkgs.callPackage ../../pkgs/plasma-smart-video-wallpaper-reborn { };
  # Widget próprio de monitor do sistema com abas CPU/RAM/GPU.
  sysmonTabs = pkgs.callPackage ../../pkgs/plasma-sysmon-tabs { };
  # Pastas do Papirus com o tom Mauve do Catppuccin Mocha.
  catppuccinPapirus = pkgs.catppuccin-papirus-folders.override {
    accent = "mauve";
    flavor = "mocha";
  };
in
{
  # Pacotes do tema, tiling (Polonium usa a API de tiles do KWin 6), cores
  # dinâmicas, wallpaper em vídeo, monitor com abas e GTK/Flatpak.
  environment.systemPackages = with pkgs; [
    # Pacotes locais construídos pelo flake.
    theme
    kwinHyprlandShortcuts
    dynamicTheme
    screenshotHelper
    videoWallpaper
    sysmonTabs
    # glib fornece gdbus, usado pelo script de pausa do plugin de vídeo.
    glib # gdbus para o script de pausa do plugin de vídeo
    # procps fornece ps, usado pelo widget de monitor do sistema.
    procps # ps usado pelo widget de monitor
    # Tiling automático estilo Hyprland via API de tiles do KWin 6.
    polonium
    # Tema de aplicativos com cantos arredondados/transparência.
    darkly
    # Cursores no estilo Bibata (tema Modern Ice configurado no system-config).
    bibata-cursors
    # Ícones Papirus com pastas Catppuccin Mocha/Mauve.
    catppuccinPapirus
    # Tema GTK que imita o visual do adwaita/Plasma.
    adw-gtk3
    # Widget de controles de mídia para a barra superior (plasmusic-toolbar).
    plasmusic-toolbar
    # Codecs multimídia do Qt 6 usados pelo plasmamusic-toolbar.
    qt6.qtmultimedia
    # Compatibilidade Qt5 usada por widgets/temas antigos do Plasma.
    qt6.qt5compat
    # Componentes declarativos do KDE para QML (usados pelo widget próprio).
    kdePackages.kdeclarative
    # Widget de barra que exibe ícone + nome da aplicação ativa.
    application-title-bar
  ];
}
