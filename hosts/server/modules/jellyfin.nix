{ ..., config, pkgs, ... }:

{
services.jellyfin = {
  enable = true;
  openFirewall = true;

  hardwareAcceleration = {
    enable = true;
    type = vaapi;
    device = "/dev/dri/renderD128";
  };
 };
}  
  
