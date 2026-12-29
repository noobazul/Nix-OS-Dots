{ ... }:

{
  services.qbittorrent = {
    enable = true;
    openFirewall = true;

  };

  users.users.qbittorrent.extraGroups = [ "media" ];

  systemd.services.qbittorrent.serviceConfig.UMask = "0002";

}

#Os diretorios de Downloads nao foram adicionados no arquivo por falta de conhecimento de quem fez portanto sera nescessario modificar atravves da interface web do qbittorrent ate que seja declarado no arquivo
