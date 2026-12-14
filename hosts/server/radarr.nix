{ lib, ... }:

{
  services.radarr = {
    enable = true;
    openFirewall = true;
  };

  users.users.radarr.extraGroups = [ "media" ];

  systemd.services.radarr.serviceConfig.UMask = lib.mkForce "0002";

}

#Gerenciamento de media e a adicao do qbittorrent nao adicionados ainda por falta de conhecimento
