{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./jellyfin.nix
    ./media.nix
    ./qbittorrent.nix
    #./radarr.nix
    ./sonarr.nix
    ./samba.nix
  ];

  networking = {
    hostName = "server";
    networkmanager.enable = true;
    firewall.allowedTCPPorts = [ 22 ];
  };

  time.timeZone = "America/Maceio";
  i18n.defaultLocale = "pt_BR.UTF-8";
  console.keyMap = "br-abnt2";

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [ intel-vaapi-driver ];
  };

  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "prohibit-password";
  };

  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIW49FH/zRZLNpbJLiEDpgkewlvFM+TguKOuMoFU3oy3 efraim@nixos"
  ];

  users.users.efraimgds = {
    isNormalUser = true;
    description = "Efraim Gomes dos Santos";
    extraGroups = [
      "networkmanager"
      "wheel"
      "media"
    ];
    packages = with pkgs; [
      git
      vim
      btop
      cpu-x
      nano
      curl
      wget
    ];
  };

  environment.systemPackages = with pkgs; [
    btop
    cpu-x
    git
    curl
    wget
    github-cli
    nano
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = "26.11";
}
