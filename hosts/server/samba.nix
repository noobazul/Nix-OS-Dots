{ ... }:

{
  services.samba = {
    enable = true;
    openFirewall = true;

    settings = {
      global = {
        "server string" = "server";
        "security" = "user";
        "map to guest" = "never";
      };

      media = {
        path = "/srv/media";
        browseable = "yes";
        "read only" = "no";
        "valid users" = "efraimgds";
        "force group" = "media";
        "create mask" = "0664";
        "directory mask" = "2775";

        home = {
          browseable = "yes";
          "read only" = "no";
          "valid users" = "efraimgds";
          path = "/home/efraimgds";

        };

      };
    };
  };
}
