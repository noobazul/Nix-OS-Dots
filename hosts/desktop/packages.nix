{ pkgs, inputs, ... }:

let
  pkgs-stable = import inputs.nixpkgs-stable {
    inherit (pkgs) system;
    config.allowUnfree = true;
  };
in
{
  environment.systemPackages = with pkgs; [
    pkgs.kdePackages.kate
    kdePackages.filelight
    cpu-x
    vesktop
    lutris
    goverlay
    unrar
    ffmpeg-full
    unzip
    cpuinfo
    cpufrequtils
    git
    protonplus
    zapfast
    vscode
    discord
    vlc
    python314
    python313
    chatgpt
    wget
    yt-dlp
    gparted
    telegram-desktop
    mangohud
    protontricks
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
    prismlauncher
    # NVIDIA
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
  ];
}
