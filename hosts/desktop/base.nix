{ pkgs, ... }:

# Configurações básicas do desktop:
# - boot EFI/systemd-boot
# - opções do Nix (flakes, buffer de download, licenças)
# - rede, fuso horário, idioma e teclado
# - impressão, áudio PipeWire e usuário principal
# - Firefox e firmware/microcódigo
{
  # Usa o systemd-boot como gerenciador de boot em modo UEFI.
  boot.loader.systemd-boot.enable = true;
  # Permite que o instalador/ativação altere as variáveis EFI da placa-mãe.
  boot.loader.efi.canTouchEfiVariables = true;

  # Ajustes do gerenciador de pacotes Nix.
  nix.settings = {
    # Buffer maior (500 MiB) para downloads de pacotes grandes.
    download-buffer-size = 524288000; # 500 MiB
    # Habilita os comandos modernos `nix` e o uso de flake.nix.
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  # Aceita pacotes para sistemas não suportados oficialmente e licenças não livres
  # (usados por drivers da NVIDIA, Steam, etc.).
  nixpkgs.config.allowUnsupportedSystem = true;
  nixpkgs.config.allowUnfree = true;

  # Nome da máquina na rede.
  networking.hostName = "nixos";

  # Rede gerenciada pelo NetworkManager (Wi-Fi, Ethernet, VPNs do Plasma).
  networking.networkmanager.enable = true;

  # Fuso horário e idioma do sistema (português do Brasil).
  time.timeZone = "America/Maceio";
  i18n.defaultLocale = "pt_BR.UTF-8";
  # Define os formatos regionais (datas, números, papel, telefone etc.) em pt_BR.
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

  # Servidor gráfico X11 (usado pelo SDDM/XWayland e como base do Plasma) e
  # layout de teclado ABNT2 configurado no nível do XKB.
  services.xserver = {
    enable = true;
    xkb = {
      layout = "br";
      variant = "";
    };
  };

  # Mapa de teclado do console TTY (fora da interface gráfica).
  console.keyMap = "us";

  # Serviço de impressão (CUPS) para impressoras locais/rede.
  services.printing.enable = true;

  # Áudio via PipeWire; PulseAudio é desativado para não conflitar.
  services.pulseaudio.enable = false;
  # Permite que processos de áudio recebam prioridade em tempo real.
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    # Suporte direto a aplicações ALSA (incluindo jogos 32-bit via Steam).
    alsa = {
      enable = true;
      support32Bit = true;
    };
    # Camada de compatibilidade com aplicações PulseAudio.
    pulse.enable = true;
  };

  # Conta principal do desktop. A senha é definida manualmente com `passwd`.
  users.users.efraim = {
    isNormalUser = true;
    description = "efraimgds";
    # Grupos extras: rede, administração (sudo) e leitura de dispositivos de entrada.
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
    ];
    # Nenhum pacote exclusivo do usuário; tudo fica em environment.systemPackages.
    packages = with pkgs; [ ];
  };

  # Instala e integra o Firefox no sistema (também aparece no menu do Plasma).
  programs.firefox.enable = true;

  # Firmware redistribuível (Wi-Fi, Bluetooth, GPU) e microcódigo da CPU AMD.
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  # Versão do formato de estado do NixOS; não alterar em upgrades.
  system.stateVersion = "25.11";
}
