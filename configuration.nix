# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.availableKernelModules = [ "nvidia_drm" "nvidia_modeset" "nvidia" "nvidia_uvm" ];
  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_xanmod_latest;

#N lembro oq esse treco

nix.settings = {
  download-buffer-size = 524288000; # 500 MiB
};


  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Maceio";

  # Select internationalisation properties.
  i18n.defaultLocale = "pt_BR.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Tentativa possivelmente falha de instalar o gnome
 services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "br";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "br-abnt2";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.efraim = {
    isNormalUser = true;
    description = "efraim";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
    #  thunderbird
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #  wget


#Tacar o flatpak de forma duvidosa
services.flatpak.enable = true;
xdg.portal = {
  enable = true;
  wlr.enable = true;
  extraPortals = [ pkgs.xdg-desktop-portal pkgs.xdg-desktop-portal-gtk ];
};

#Drivers NVIDIA
services.xserver.videoDrivers = ["nvidia"];
hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
};
# Fix Hardware acceleration routing for browsers
environment.variables = {
    MOZ_DISABLE_RDD_SANDBOX = "1";
    LIBVA_DRIVER_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    NVD_BACKEND = "direct";
    EGL_PLATFORM = "wayland";
    WLR_NO_HARDWARE_CURSORS = "1";
};

# Docker GPU Support
virtualisation.docker = {
        enableNvidia = true;
};

# Enable Container support
hardware.nvidia-container-toolkit.enable = true;

# Enable OpenGL
hardware.graphics = {
enable = true;
enable32Bit = true;
};

environment.sessionVariables = {
  LD_LIBRARY_PATH = "/run/opengl-driver/lib";
  GBM_BACKEND = "nvidia-drm";
  __GLX_VENDOR_LIBRARY_NAME = "nvidia";
};

#Cuda
#nixpkgs.config.cudaSupport = true;

  environment.systemPackages = with pkgs; [
pkgs.kdePackages.kate
cpu-x
vesktop
brave
unrar
xarchiver
gedit
ffmpeg-full
unzip
cpuinfo
nwg-look
cpupower-gui
cpufrequtils
git
protonplus
zapzap
heroic
boxbuddy
distrobox
sunshine
pcsx2
obs-studio
discord
python314
rpcs3
python313
gearlever
yt-dlp
mangohud
protontricks
mangojuice
mdadm
#Nvidia
libva-utils
vdpauinfo
vulkan-tools
vulkan-validation-layers
libvdpau-va-gl
egl-wayland
wgpu-utils
gnome-tweaks
mesa
libglvnd
nvitop
libGL
vulkan-loader
vulkan-validation-layers
nvidia-vaapi-driver
];

#Zerotier
services.zerotierone = {
  enable = true;
  joinNetworks = [
    "154a350c86471335"
  ];
};

#Rodar appimage no Nix
programs.appimage = {
  enable = true;
  binfmt = true;
};

programs.steam = {
  enable = true; # Master switch, already covered in installation
  remotePlay.openFirewall = true;  # For Steam Remote Play
  dedicatedServer.openFirewall = true; # For Source Dedicated Server hosting
  # Other general flags if available can be set here.
};

#Instalar o Gamemode para Games e Jogos

programs.gamemode.enable = true;

#Tailscale

services.tailscale.enable = true;

#Faz algo
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Habilita suporte a mdadm
  boot.swraid = {
    enable = true;
    mdadmConf = ''
      ARRAY /dev/md0 metadata=1.2 UUID=f9fb0e97:43188e31:098d262f:7136fb48
    '';
  };

  # Monta automaticamente na inicialização
  fileSystems."/home/efraim/Raid" = {
    device = "/dev/md0";
    fsType = "btrfs";
    options = [ "defaults" "nofail" ];  # nofail: não trava o boot se falhar
  };




#Montar o HD/SSD
#fileSystems."/home/efraim/Jogos" = {
#    device = "/dev/disk/by-uuid/35e2a56f-027c-4d3b-992f-effce3caae43";
#    fsType = "btrfs";
#    options = [ "relatime" "nofail" "x-gvfs-show" "rw" ];
#  };
#}

#MT Trampo

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

}

