{ pkgs, ... }:

# Camada de ambiente gráfico:
# - Plasma 6 como desktop
# - SDDM em Wayland com tema próprio baseado no wallpaper Flow
# - Flatpak
# - certificado do krdpserver (Monitor Virtual do KDE Connect)
# - portais XDG priorizando KDE/GTK
let
  # Caminho da imagem estática Flow usada como fundo do SDDM.
  flowWallpaper = "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/Flow/contents/images/5120x2880.jpg";

  # Tema do SDDM estático com o visual do Hyprland Mocha (fundo Flow, blur e
  # campo de senha arredondado). As opções abaixo são repassadas ao tema
  # where-is-my-sddm-theme no momento do build.
  sddmTheme = pkgs.where-is-my-sddm-theme.override {
    themeConfig.General = {
      # Imagem de fundo e modo de preenchimento sem distorcer.
      background = flowWallpaper;
      backgroundMode = "aspect";
      # Cor sólida exibida enquanto a imagem carrega.
      backgroundFill = "#1e1e2e";
      # Cores de texto e do campo de senha (tema escuro translúcido).
      basicTextColor = "#cdd6f4";
      passwordInputBackground = "#cc1e1e2e";
      passwordInputRadius = 14;
      passwordInputWidth = 0.32;
      passwordFontSize = 32;
      passwordTextColor = "#cdd6f4";
      passwordCursorColor = "#cba6f7";
      # Mascara a senha com asteriscos.
      passwordMask = true;
      passwordCharacter = "*";
      # Desfoque do fundo atrás do formulário de login.
      blurRadius = 18;
      # Fontes da tela de login.
      font = "Noto Sans";
      helpFont = "Noto Sans";
      helpFontSize = 16;
      # Mostra apenas os campos essenciais; usuário/sessão ficam ocultos.
      showUsersByDefault = false;
      showSessionsByDefault = false;
      showUserRealNameByDefault = true;
    };
  };
in
{
  # Habilita o ambiente de desktop KDE Plasma 6.
  services.desktopManager.plasma6.enable = true;

  # Gerenciador de login SDDM rodando nativamente em Wayland com o tema acima.
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "${sddmTheme}/share/sddm/themes/where_is_my_sddm_theme";
    # Pacotes necessários para o tema QML do SDDM funcionar (Qt5Compat e SVG).
    extraPackages = [
      sddmTheme
      pkgs.qt6.qt5compat
      pkgs.qt6.qtsvg
    ];
  };

  # Suporte a aplicativos Flatpak (gerenciados pelo usuário, não pelo flake).
  services.flatpak.enable = true;

  # Gera certificado/chave TLS do krdpserver para o usuário efraim e abre as
  # portas TCP 5900-5920 usadas pelo Monitor Virtual do KDE Connect.
  services.krdpCertificates.users = [ "efraim" ];

  # KDE como portal principal (screen share, seletor de arquivos, tema/cores
  # para Flatpak/GTK), com GTK como fallback.
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
    # Ordem de preferência dos portais e implementações específicas.
    config.common = {
      default = [
        "kde"
        "gtk"
      ];
      # Tema/cores (Settings) lidos primeiro pelo KDE e depois pelo GTK.
      "org.freedesktop.impl.portal.Settings" = [
        "kde"
        "gtk"
      ];
      # Cofre de senhas/chaves pelo KWallet.
      "org.freedesktop.impl.portal.Secret" = [ "kwallet" ];
      # Notificações pelo plasmanotify.
      "org.freedesktop.impl.portal.Notification" = [ "plasmanotify" ];
    };
  };
}
