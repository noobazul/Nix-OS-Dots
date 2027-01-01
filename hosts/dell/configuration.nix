{ pkgs, ... }:

{
  # Inclui as configurações detectadas para o hardware deste computador.
  imports = [ ./hardware-configuration.nix ];

  # Kernel LTS estável (bom suporte ao Haswell/i3-4005U e hardware mais antigo).
  boot.kernelPackages = pkgs.linuxPackages_6_18;

  # pcie_aspm=off pode evitar problemas de energia em hardware antigo.
  boot.kernelParams = [ "pcie_aspm=off" ];

  boot.extraModprobeConfig = "options ath9k nohwcrypt=1 ps_enable=0";

  # Inicializa o sistema usando systemd-boot em modo EFI.
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
    timeout = 3;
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

  # ---- zram: swap em RAM comprimida (ideal para 8 GB DDR3 + SSD pequeno) ----
  # Evita gravar swap no SSD, reduzindo desgaste e sendo mais rápido que swap em disco.
  zramSwap.enable = true;
  zramSwap.algorithm = "zstd";

  # Define o nome do computador e gerencia a conexão de rede.
  networking = {
    hostName = "Dell";
    networkmanager = {
      enable = true;
    };
    # SSH + RDP (KRDP / Área de Trabalho Remota do Plasma).
    firewall.allowedTCPPorts = [
      22
      3389
    ];
    firewall.allowedUDPPorts = [ 3389 ];
  };

  # Certificado/chave do krdpserver para o usuário local (abre 5900-5920 também).
  services.krdpCertificates.users = [ "efraimgds" ];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true; # Exibe nível de bateria de fones de ouvido
        FastConnectable = true;
      };
    };
  };

  # Fuso horário, idioma e mapa de teclas.
  time.timeZone = "America/Maceio";
  i18n.defaultLocale = "pt_BR.UTF-8";
  console.keyMap = "br-abnt2";

  # Módulos locais: busca Nixpkgs (KRunner) e idioma pt_BR.
  # O tema Windows 11 é habilitado pela flake (mods + "/windows-modern.nix").
  services.nixpkgs-search.enable = true;
  services.pt-br-locale.enable = true;

  # Interface gráfica, tela de login, impressão e áudio.
  services = {
    xserver = {
      enable = true;
      xkb = {
        layout = "br";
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

  # Permite que serviços de áudio usem prioridades em tempo real.
  security.rtkit.enable = true;

  # SSH habilitado (chaves devem ser adicionadas em hardware-configuration.nix ou via sops/secrets).
  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "prohibit-password";

  };

  # Cria a conta principal e instala o Kate para esse usuário.
  users.users.efraimgds = {
    isNormalUser = true;
    description = "Efraim Gomes dos Santos";
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
    ];
    packages = [ pkgs.kdePackages.kate ];
  };

  # Instala o KDE Connect e libera as portas 1714-1764 do protocolo.
  programs.kdeconnect = {
    enable = true;
    openFirewall = true;
  };

  environment.systemPackages = with pkgs; [
    wget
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
    gamescope
    chatgpt
    opencode-desktop
    nixfmt
    fluxer-bin
    qbittorrent
    yt-dlp
    unrar
    unzip
    fcitx5
    wine
    kdePackages.krdc
    kdePackages.krdp
    rustconn
    adwaita-icon-theme
    remmina
  ];

  programs.gpu-screen-recorder.ui.enable = true;

  # Ativa o Firefox e permite instalar pacotes com licença não livre.
  programs.firefox.enable = true;
  nixpkgs.config.allowUnfree = true;

  # Rodar AppImage no Nix.
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Steam e firewall para Remote Play / Source Dedicated Server.
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # Gamemode para jogos.
  programs.gamemode.enable = true;

  # Flatpak e portais.
  services.flatpak.enable = true;
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  # Buffer de download maior no Nix, útil para downloads grandes.
  nix.settings = {
    download-buffer-size = 524288000; # 500 MiB
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  # Nota: seu notebook já usa iwd como backend de Wi-Fi
  # (networking.networkmanager.wifi.backend = "iwd"), que é uma alternativa
  # ao wpa_supplicant e costuma ser mais estável em hardware antigo (Haswell).
  # Se precisar forçar uma versão específica do wpa_supplicant (ex.: 2.10),
  # descomente e ajuste o hash exato do source:
  #
  # nixpkgs.config.packageOverrides = pkgs: {
  #   wpaSupplicant = pkgs.wpaSupplicant.overrideAttrs (old: {
  #     version = "2.10";
  #     # hash = pkgs.lib.fakeSha256; # substitua pelo hash real (sha256)
  #   });
  # };

  # Versão original da instalação; não altere durante atualizações do sistema.
  system.stateVersion = "26.11";
}
