{ pkgs, ... }:

let
  theme = pkgs.callPackage ../../pkgs/kde-theme-hyprland { };
  kwinHyprlandShortcuts = pkgs.callPackage ../../pkgs/kwin-hyprland-shortcuts { };
  screenshotHelper = pkgs.callPackage ../../pkgs/kde-material-you-colors-screenshot-helper { };
  dynamicTheme = pkgs.callPackage ../../pkgs/kde-dynamic-theme {
    kde-material-you-colors-screenshot-helper = screenshotHelper;
  };
  videoWallpaper = pkgs.callPackage ../../pkgs/plasma-smart-video-wallpaper-reborn { };
  sysmonTabs = pkgs.callPackage ../../pkgs/plasma-sysmon-tabs { };
  catppuccinPapirus = pkgs.catppuccin-papirus-folders.override {
    accent = "mauve";
    flavor = "mocha";
  };
in
{
  # Pacotes do tema, tiling (Polonium usa a API de tiles do KWin 6), cores
  # dinâmicas, wallpaper em vídeo, monitor com abas e GTK/Flatpak.
  environment.systemPackages = with pkgs; [
    theme
    kwinHyprlandShortcuts
    dynamicTheme
    screenshotHelper
    videoWallpaper
    sysmonTabs
    glib # gdbus para o script de pausa do plugin de vídeo
    procps # ps usado pelo widget de monitor
    polonium
    darkly
    bibata-cursors
    catppuccinPapirus
    adw-gtk3
    plasmusic-toolbar
    qt6.qtmultimedia
    qt6.qt5compat
    kdePackages.kdeclarative
    application-title-bar
  ];
}
