{ lib, pkgs, ... }:

# Serviço de usuário e hooks de ativação do Home Manager:
# - serviço systemd kde-material-you-colors (cores dinâmicas do wallpaper)
# - remoção do antigo script que fixava o wallpaper Flow
# - preenchimento do padding de tiling por output no kwinrc
let
  # Helper de screenshot (captura o desktop para extrair cores de vídeos).
  screenshotHelper = pkgs.callPackage ../../../pkgs/kde-material-you-colors-screenshot-helper { };
  # Pacote do daemon + hook que aplica o esquema dinâmico no Plasma/GTK/Vesktop.
  dynamicTheme = pkgs.callPackage ../../../pkgs/kde-dynamic-theme {
    kde-material-you-colors-screenshot-helper = screenshotHelper;
  };
in
{
  # Versão do estado do Home Manager.
  home.stateVersion = "25.11";

  # Gera cores Material You a partir do wallpaper atual (imagem, slideshow
  # ou vídeo via screenshot helper) e sincroniza Plasma/Konsole/GTK/Vesktop.
  systemd.user.services.kde-material-you-colors = {
    Unit = {
      Description = "Cores dinâmicas Material You a partir do wallpaper (imagem ou vídeo)";
      # Encerra/reinicia o serviço junto com a sessão gráfica.
      PartOf = [ "graphical-session.target" ];
      # Só inicia depois do Plasma/PlasmaShell estarem prontos.
      After = [
        "graphical-session.target"
        "plasma-plasmashell.service"
      ];
    };
    Service = {
      Type = "simple";
      # Executa o wrapper kde-theme-daemon (kde-material-you-colors + hook).
      ExecStart = "${dynamicTheme}/bin/kde-theme-daemon";
      # Reinicia em caso de falha, com 3s de espera.
      Restart = "on-failure";
      RestartSec = 3;
    };
    # Inicia junto com a sessão gráfica do usuário.
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # Remove o desktop-script antigo que forçava o wallpaper Flow a cada
  # execução; agora o wallpaper escolhido pelo usuário é preservado.
  home.activation.cleanupLegacyPlasmaWallpaper = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD ${pkgs.coreutils}/bin/rm -f \
      "$HOME/.local/share/plasma-manager/data/desktop_script_wallpaper_picture.js" \
      "$HOME/.local/share/plasma-manager/scripts/3_desktop_script_wallpaper_picture.sh" \
      "$HOME/.local/share/plasma-manager/last_run_desktop_script_wallpaper_picture"
  '';

  # O KWin lê o padding de tiling por desktop+output. O plasma-manager só
  # escreve a chave global [Tiling] padding, que o KWin 6.8 consome e apaga.
  # Aqui preenchemos as entradas por output encontradas no kwinoutputconfig.
  home.activation.kwinTilingPadding =
    lib.hm.dag.entryAfter
      [
        # Espera o plasma-manager escrever os arquivos e configurar o Plasma.
        "writeBoundary"
        "configure-plasma"
      ]
      ''
        # Só executa se o KWin já tiver salvo a configuração de saídas/monitores.
        if [ -f "$HOME/.config/kwinoutputconfig.json" ]; then
          # Extrai o UUID de cada monitor (output) configurado no KWin.
          ${pkgs.jq}/bin/jq -r '.[] | select(.name == "outputs") | .data[].uuid' \
            "$HOME/.config/kwinoutputconfig.json" 2>/dev/null | while IFS= read -r uuid; do
            [ -n "$uuid" ] || continue
            # Aplica padding 10 em cada um dos 5 desktops para esse monitor.
            for desktop in 1 2 3 4 5; do
              $DRY_RUN_CMD ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 \
                --file kwinrc \
                --group Tiling \
                --group "Desktop_$desktop" \
                --group "$uuid" \
                --key padding 10
            done
          done
        fi
      '';
}
