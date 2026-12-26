{
  config,
  pkgs,
  inputs,
  mods,
  ...
}:

let
  pkgs-stable = import inputs.nixpkgs-stable {
    inherit (pkgs) system;
    config.allowUnfree = true;
  };
in

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    (mods + "/eac.nix")
    (mods + "/foreground-booster.nix")
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.availableKernelModules = [
    "nvidia_drm"
    "nvidia_modeset"
    "nvidia"
    "nvidia_uvm"
  ];

  # Enable redistributable firmware and AMD CPU microcode updates.
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  #N lembro oq esse treco faz

  nix.settings = {
    download-buffer-size = 524288000; # 500 MiB
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  #O nome ja diz oq faz
  nixpkgs.config.allowUnsupportedSystem = true;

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

  services.xserver = {
    # Enable the X11 windowing system.
    enable = true;
    # Configure keymap in X11
    xkb = {
      layout = "br";
      variant = "";
    };
    videoDrivers = [ "nvidia" ];
  };

  # Tentativa possivelmente falha de instalar o kde
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm = {
    enable = true;

    #Tentativa possivelmente bugada de instalar o wayland no sddm
    wayland.enable = true;
  };

  #Instala o KDE Connect

  programs.kdeconnect = {

    enable = true;
    openFirewall = true;

  };
  # Configure console keymap
  console.keyMap = "us";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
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
    description = "efraimgds";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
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
    extraPortals = [
      pkgs.xdg-desktop-portal
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  #Drivers NVIDIA
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
  };
  # Fix Hardware acceleration routing for browsers
  environment.variables = {
    NIXOS_OZONE_WL = "1";
    LIBVA_DRIVER_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    NVD_BACKEND = "direct";
  };

  # Enable Container support
  hardware.nvidia-container-toolkit.enable = true;

  # Enable OpenGL
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  #Cuda
  #nixpkgs.config.cudaSupport = true;

  environment.systemPackages =
    with pkgs;
    [
      pkgs.kdePackages.kate
      kdePackages.filelight
      cpu-x
      vesktop
      lutris
      goverlay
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
      lmstudio
      git
      protonplus
      zapfast
      vscode
      heroic-unwrapped
      boxbuddy
      distrobox
      pcsx2
      obs-studio
      discord
      vlc
      python314
      python313
      chatgpt
      wget
      inputs.app-manager.packages.x86_64-linux.default
      inputs.drift.packages.${pkgs.stdenv.hostPlatform.system}.default
      yt-dlp
      gparted
      telegram-desktop
      mangohud
      protontricks
      mangojuice
      nixfmt
      qbittorrent
      lact
      gamescope
      android-tools
      qtscrcpy
      fluxer-bin
      wine
      epic-games-launcher
      opencode-desktop
      kdePackages.krdc
      gpu-screen-recorder-ui
      prismlauncher
      #Nvidia
      libva-utils
      vdpauinfo
      vulkan-tools
      vulkan-validation-layers
      libvdpau-va-gl
      egl-wayland
      wgpu-utils
      mesa
      libglvnd
      nvitop
      libGL
      vulkan-loader
      nvidia-vaapi-driver
      pciutils
      mesa-demos
    ]
    ++ (with pkgs-stable; [
      wolfssl
      rpcs3
      zed-editor
    ]);

  #Rodar appimage no Nix
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  programs.steam = {
    enable = true; # Master switch, already covered in installation
    remotePlay.openFirewall = true; # For Steam Remote Play
    dedicatedServer.openFirewall = true; # For Source Dedicated Server hosting
    # Other general flags if available can be set here.
  };

  #Instalar o Gamemode para Games e Jogos

  programs.gamemode.enable = true;

  # Prioriza automaticamente processos em primeiro plano e aplica
  # regras modernas de performance para jogos e aplicações interativas.
  services.ananicy = {
    enable = true;
    package = pkgs.ananicy-cpp;
    rulesProvider = pkgs.ananicy-rules-cachyos;
  };

  #Tailscale

  services.tailscale.enable = true;

  #Sunshine

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true; # Necessário para KMS/captura de tela no Wayland/X11
    openFirewall = true; # Isso aqui já abre as portas automaticamente no firewall!
  };

  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "zt+" ];
    # Portas TCP necessárias para o Sunshine/Moonlight
    allowedTCPPorts = [
      47984
      47989
      48010
    ];
    # Portas UDP necessárias para o streaming de vídeo e áudio
    allowedUDPPorts = [
      47998
      47999
      48000
      48002
      48010
    ];
  };

  # Montar automaticamente os SSDs de dados (sem impedir o boot se estiverem ausentes).
  fileSystems."/mnt/ssd-btrfs" = {
    device = "/dev/disk/by-uuid/6a44298f-c45c-41db-af5f-4106aac481ee";
    fsType = "btrfs";
    options = [ "nofail" ];
  };

  fileSystems."/mnt/ssd-ext4" = {
    device = "/dev/disk/by-uuid/0c743f6f-b22f-471e-aa37-b636c1914a5c";
    fsType = "ext4";
    options = [ "nofail" ];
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
