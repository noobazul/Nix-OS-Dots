{ pkgs, ... }:

# Pacotes extras instalados globalmente no desktop. Os pacotes do tema,
# tiling, cores dinâmicas e widgets próprios ficam em
# modules/kde-hyprland/packages.nix para manter este arquivo com o restante
# do software do dia a dia.
{
  environment.systemPackages = with pkgs; [
    pkgs.kdePackages.kate
    kdePackages.filelight
    cpu-x
    cpuinfo
    cpufrequtils
    lact
    nvitop
    pciutils
    vesktop
    telegram-desktop
    chatgpt
    opencode-desktop
    lutris
    rustconn
    heroic
    prismlauncher
    mangohud
    goverlay
    gamescope
    protonplus
    protontricks
    wine
    epic-games-launcher
    vlc
    ffmpeg-full
    yt-dlp
    qbittorrent
    gparted
    git
    vscode
    python314
    python313
    nixfmt
    unrar
    unzip
    android-tools
    qtscrcpy
    kdePackages.krdc
    kdePackages.krdp
    zapfast
    fluxer-bin
    wget
    adwaita-icon-theme
    remmina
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
