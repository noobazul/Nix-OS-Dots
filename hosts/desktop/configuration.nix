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
    ./hardware-configuration.nix
    ./base.nix
    ./desktop.nix
    ./graphics.nix
    ./services.nix
    ./packages.nix
    ./storage.nix
    (mods + "/krdp-certificates.nix")
    (mods + "/eac.nix")
    (mods + "/foreground-booster.nix")
    (mods + "/kde-hyprland/default.nix")
    inputs.home-manager.nixosModules.home-manager
  ];
}
