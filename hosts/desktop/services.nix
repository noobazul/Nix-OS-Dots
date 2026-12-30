{ pkgs, ... }:

{
  programs.kdeconnect = {
    enable = true;
    openFirewall = true;
  };

  # Rodar AppImage no Nix
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  programs.gamemode.enable = true;

  # GPU Screen Recorder + overlay UI. O módulo NixOS é necessário para criar os
  # wrappers com capabilities:
  #   /run/wrappers/bin/gsr-global-hotkeys (cap_setuid+ep -> atalhos Alt+Z etc.)
  #   /run/wrappers/bin/gsr-kms-server (cap_sys_admin+ep -> captura KMS)
  # Sem esses wrappers os atalhos globais não conseguem ler /dev/input.
  programs.gpu-screen-recorder.ui.enable = true;

  # Prioriza processos em primeiro plano com regras de performance para jogos.
  services.ananicy = {
    enable = true;
    package = pkgs.ananicy-cpp;
    rulesProvider = pkgs.ananicy-rules-cachyos;
  };

  services.tailscale.enable = true;

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true; # Necessário para KMS/captura de tela no Wayland/X11
    openFirewall = true;
  };

  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "zt+" ];
    # Portas TCP necessárias para o Sunshine/Moonlight
    allowedTCPPorts = [
      47984
      47989
      48010
    ];
    # Portas UDP necessárias para streaming de vídeo e áudio
    allowedUDPPorts = [
      47998
      47999
      48000
      48002
      48010
    ];
  };
}
