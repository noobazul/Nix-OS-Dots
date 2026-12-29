{ config, pkgs, ... }:

{
  boot.initrd.availableKernelModules = [
    "nvidia_drm"
    "nvidia_modeset"
    "nvidia"
    "nvidia_uvm"
  ];

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    # powerManagement.enable já ativa nvidia-suspend/resume/hibernate e
    # NVreg_PreserveVideoMemoryAllocations=1 no módulo do kernel.
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
  };

  # Evita perda de memória de vídeo no suspend/resume (arquivo temporário
  # persistente em vez de tmpfs).
  boot.kernelParams = [ "nvidia.NVreg_TemporaryFilePath=/var/tmp" ];

  # Hardware acceleration routing for browsers
  environment.variables = {
    NIXOS_OZONE_WL = "1";
    GTK_THEME = "adw-gtk3-dark";
    LIBVA_DRIVER_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    NVD_BACKEND = "direct";
  };

  hardware.nvidia-container-toolkit.enable = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
}
