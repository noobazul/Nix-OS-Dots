{
  services.jellyfin = {
    enable = true;
    openFirewall = true;

    hardwareAcceleration = {
      enable = true;
      type = "vaapi";
      device = "/dev/dri/renderD128";
    };
  };

  users.users.jellyfin = {
    isNormalUser = true;
    description = "Jellyfin Media Server";
    extraGroups = [ "media" ];
  };

}
