{ pkgs, ... }:

# Pacotes extras instalados globalmente no desktop. Os pacotes do tema,
# tiling, cores dinâmicas e widgets próprios ficam em
# modules/kde-hyprland/packages.nix para manter este arquivo com o restante
# do software do dia a dia.
{
  environment.systemPackages = with pkgs; [
    # KDE e utilitários de arquivos
    pkgs.kdePackages.kate # editor de texto do KDE
    kdePackages.filelight # analisador de uso de disco
    # Monitoramento e informações do sistema
    cpu-x
    cpuinfo
    cpufrequtils
    lact # controle de fans/GPU AMD
    nvitop # monitor de GPU NVIDIA no terminal
    pciutils
    # Comunicação e navegadores
    vesktop # cliente Discord com suporte a Wayland/QuickCSS
    telegram-desktop
    chatgpt
    opencode-desktop
    # Jogos, emulação e overclock/overlay
    lutris
    heroic
    prismlauncher
    mangohud
    goverlay
    gamescope
    protonplus
    protontricks
    wine
    epic-games-launcher
    # Vídeo, áudio, imagem e downloads
    vlc
    ffmpeg-full
    yt-dlp
    qbittorrent
    gparted
    # Desenvolvimento e terminal
    git
    vscode
    python314
    python313
    nixfmt
    # Arquivos compactados
    unrar
    unzip
    # Android
    android-tools
    qtscrcpy
    # Acesso remoto (cliente RDP usado pelo Monitor Virtual do KDE Connect)
    kdePackages.krdc
    # Outros utilitários
    zapfast
    fluxer-bin
    wget
    # Ferramentas de vídeo/GPU (VA-API, VDPAU, Vulkan, OpenGL, NVIDIA)
    libva-utils
    vdpauinfo
    vulkan-tools
    vulkan-validation-layers
    libvdpau-va-gl
    egl-wayland
    wgpu-utils
    mesa
    libglvnd
    libGL
    vulkan-loader
    nvidia-vaapi-driver
    mesa-demos
  ];
}
