{ inputs, mods, ... }:

# Host desktop (NixOS + KDE Plasma estilo Hyprland).
# A configuração foi dividida por assunto em arquivos irmãos:
#   base.nix       -> bootloader, locale, rede, usuário, áudio, X11
#   desktop.nix    -> Plasma 6, SDDM, Flatpak e portais XDG
#   graphics.nix   -> NVIDIA, aceleração de vídeo e suspend/resume
#   services.nix   -> KDE Connect, Steam, Sunshine, Tailscale, firewall...
#   packages.nix   -> pacotes instalados no sistema
#   storage.nix    -> SSDs extras (os discos principais ficam no hardware-configuration.nix)
{
  imports = [
    # Hardware detectado pelo nixos-generate-config (discos, filesystems, etc.).
    ./hardware-configuration.nix
    # Configuração básica do sistema (boot, rede, usuário, áudio).
    ./base.nix
    # Plasma 6, SDDM, Flatpak e portais XDG.
    ./desktop.nix
    # Driver NVIDIA, aceleração e suspend/resume.
    ./graphics.nix
    # Serviços (KDE Connect, Steam, Sunshine, Tailscale, firewall...).
    ./services.nix
    # Pacotes instalados no sistema.
    ./packages.nix
    # SSDs extras montados sob demanda.
    ./storage.nix
    # Gera certificado TLS do krdpserver e abre portas 5900-5920.
    (mods + "/krdp-certificates.nix")
    # Kernel CachyOS e ajustes de Easy Anti-Cheat/Secure Boot.
    (mods + "/eac.nix")
    # Aumenta prioridade/VRAM de processos em primeiro plano (jogos).
    (mods + "/foreground-booster.nix")
    # Desktop KDE estilo Hyprland (tema, tiling, painéis, cores dinâmicas).
    (mods + "/kde-hyprland/default.nix")
    # Módulo NixOS do Home Manager (usado pelo módulo kde-hyprland acima).
    inputs.home-manager.nixosModules.home-manager
  ];
}
