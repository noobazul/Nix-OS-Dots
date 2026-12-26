{ pkgs, ... }:

{
  # Inclui as configurações detectadas para o hardware deste computador.
  imports = [ ./hardware-configuration.nix ];

  boot.kernelPackages = pkgs.linuxPackages_6_18;

  boot.kernelParams = [ "pcie_aspm=off" ];

  boot.extraModprobeConfig = "options ath9k nohwcrypt=1 ps_enable=0";

  # Inicializa o sistema usando systemd-boot em modo EFI.
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  # Firmware, microcódigo e aceleração para o Intel Haswell (HD Graphics 4400).
  hardware = {
    enableRedistributableFirmware = true;
    cpu.intel.updateMicrocode = true;
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = [ pkgs.intel-vaapi-driver ];
    };
  };

  # Define o nome do computador e gerencia a conexão de rede.
  networking = {
    hostName = "Dell";
    networkmanager = {
      enable = true;
      wifi.backend = "iwd";
    };
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true; # Enables battery level display for earbuds
        FastConnectable = true;
      };
    };
  };

  # Define o fuso horário, o idioma padrão e o mapa de teclas do console.
  time.timeZone = "America/Maceio";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "br-abnt2";

  # Configura a interface gráfica, a tela de login, a impressão e o áudio.
  services = {
    xserver = {
      enable = true;
      xkb = {
        layout = "br"; # Layout brasileiro para teclado gráfico.
        variant = "";
      };
    };

    displayManager.sddm.enable = true; # Tela de login.
    desktopManager.plasma6.enable = true; # Ambiente KDE Plasma 6.
    libinput.enable = true; # Touchpad e dispositivos de entrada.
    printing.enable = true; # Serviço de impressão.
    pulseaudio.enable = false; # O PipeWire fornece os serviços de áudio.
    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true; # Áudio ALSA para aplicativos de 32 bits.
      };
      pulse.enable = true; # Compatibilidade com aplicativos PulseAudio.
    };
    upower.enable = true; # Bateria e gerenciamento de energia no Plasma.
    thermald.enable = true; # Controle térmico para o processador Intel.
    power-profiles-daemon.enable = true;
  };

  programs.singularity-desktop.enable = true;

  # Permite que serviços de áudio usem prioridades em tempo real.
  security.rtkit.enable = true;

  # Cria a conta principal e instala o Kate para esse usuário.
  users.users.efraimgds = {
    isNormalUser = true;
    description = "Efraim Gomes dos Santos";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    packages = [ pkgs.kdePackages.kate ];
  };

  #Instala o Kde Connect

  programs.kdeconnect = {
    enable = true;
    openFirewall = true;
  };

  environment.systemPackages = with pkgs; [
    wget
    epic-games-launcher
    curl
    git
    bluez
    pkgs.kdePackages.bluedevil
    bluez-tools
    vscode
    btop
    cpu-x
    brave
    gimp
    vlc
    obs-studio
    vesktop
    zapfast
    protonplus
    telegram-desktop
    mangohud
    goverlay
    heroic
    lutris
    obs-studio
    gamescope
    chatgpt
    opencode-desktop
    nixfmt
    fluxer-bin
    ananicy-rules-cachyos
    qbittorrent
    yt-dlp
    unrar
    unzip
    fcitx5
    wine
    kdePackages.krdc
  ];
  # Ativa o Firefox e permite instalar pacotes com licença não livre.
  programs.firefox.enable = true;
  nixpkgs.config.allowUnfree = true;

  #Rodar appimage no Nix
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  #Instala a steam e abre a porta do firewall para o Remote Play e para o Source Dedicated Server hosting
  programs.steam = {
    enable = true; # Master switch, already covered in installation
    remotePlay.openFirewall = true; # For Steam Remote Play
    dedicatedServer.openFirewall = true; # For Source Dedicated Server hosting
    # Other general flags if available can be set here.
  };

  #Instalar o Gamemode para Games e Jogos

  programs.gamemode.enable = true;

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

  # Configura o Nix para usar um buffer de download maior, útil para downloads grandes.

  nix.settings = {
    download-buffer-size = 524288000; # 500 MiB
  };

  # Versão original da instalação; não altere durante atualizações do sistema.
  system.stateVersion = "26.11";
}
