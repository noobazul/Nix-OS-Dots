{ pkgs, ... }:

{
  # Inclui as configurações detectadas para o hardware deste computador.
  imports = [ ./hardware-configuration.nix ];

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
    networkmanager.enable = true;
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
  ];
  # Ativa o Firefox e permite instalar pacotes com licença não livre.
  programs.firefox.enable = true;
  nixpkgs.config.allowUnfree = true;

  # Versão original da instalação; não altere durante atualizações do sistema.
  system.stateVersion = "26.11";
}
