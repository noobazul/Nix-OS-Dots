{ pkgs, ... }:

let
  flowWallpaper = "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/Flow/contents/images/5120x2880.jpg";

  # Tema do SDDM estático com o visual do Hyprland Mocha.
  sddmTheme = pkgs.where-is-my-sddm-theme.override {
    themeConfig.General = {
      background = flowWallpaper;
      backgroundMode = "aspect";
      backgroundFill = "#1e1e2e";
      basicTextColor = "#cdd6f4";
      passwordInputBackground = "#cc1e1e2e";
      passwordInputRadius = 14;
      passwordInputWidth = 0.32;
      passwordFontSize = 32;
      passwordTextColor = "#cdd6f4";
      passwordCursorColor = "#cba6f7";
      passwordMask = true;
      passwordCharacter = "*";
      blurRadius = 18;
      font = "Noto Sans";
      helpFont = "Noto Sans";
      helpFontSize = 16;
      showUsersByDefault = false;
      showSessionsByDefault = false;
      showUserRealNameByDefault = true;
    };
  };
in
{
  services.desktopManager.plasma6.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "${sddmTheme}/share/sddm/themes/where_is_my_sddm_theme";
    extraPackages = [
      sddmTheme
      pkgs.qt6.qt5compat
      pkgs.qt6.qtsvg
    ];
  };

  services.flatpak.enable = true;

  # Certificado do krdpserver (Monitor Virtual do KDE Connect) + portas RDP.
  services.krdpCertificates.users = [ "efraim" ];

  # KDE como portal principal (screen share, seletor de arquivos, tema/cores
  # para Flatpak/GTK), com GTK como fallback.
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
    config.common = {
      default = [
        "kde"
        "gtk"
      ];
      "org.freedesktop.impl.portal.Settings" = [
        "kde"
        "gtk"
      ];
      "org.freedesktop.impl.portal.Secret" = [ "kwallet" ];
      "org.freedesktop.impl.portal.Notification" = [ "plasmanotify" ];
    };
  };
}
