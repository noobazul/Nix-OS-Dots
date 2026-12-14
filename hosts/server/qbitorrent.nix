{ ... }:

{
  services.qbittorrent = {
    enable = true;
    openFirewall = true;

  };

  users.users.qbittorrent.extraGroups = [ "media" ];

  systemd.services.qbittorrent.serviceConfig.Umask = "0002";

}
