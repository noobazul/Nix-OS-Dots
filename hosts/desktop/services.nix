{ pkgs, ... }:

# Serviços e recursos do desktop:
# - KDE Connect (integração com celular/notebook)
# - AppImage via binfmt
# - Steam, Gamemode e ananicy-cpp
# - GPU Screen Recorder com wrappers de capabilities
# - Tailscale e Sunshine (streaming de jogos)
# - firewall básico confiando na interface Tailscale (zt+)
{
  # KDE Connect: pareamento e plugins (incluindo Monitor Virtual).
  # openFirewall libera as portas TCP/UDP 1714-1764 usadas pelo protocolo.
  programs.kdeconnect = {
    enable = true;
    openFirewall = true;
  };

  # Permite executar AppImages diretamente pelo kernel via binfmt_misc.
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Steam com portas do Remote Play e servidor dedicado abertas no firewall.
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # Gamemode: eleva prioridade de CPU/GPU quando jogos pedem.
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

  # VPN/rede privada Tailscale; a interface zt+ é confiada no firewall abaixo.
  services.tailscale.enable = true;

  # Sunshine: servidor de streaming de jogos (cliente Moonlight) com captura KMS.
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true; # Necessário para KMS/captura de tela no Wayland/X11
    openFirewall = true; # Abre as portas TCP/UDP exigidas pelo Sunshine
  };

  # Firewall do sistema; zt+ (Tailscale) tem tráfego livre entre dispositivos da rede.
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "zt+" ];
  };

  # Scrub automático do Btrfs para detectar e corrigir erros de disco.
  #  btrfs.autoScrub = {
  #    enable = true;
  #   interval = "weekly";
  #   filesystems = [ "/" ];
  # };
}
