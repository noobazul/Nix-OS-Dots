{ pkgs, inputs, ... }:

let
  pkgs-stable = import inputs.nixpkgs-stable {
    inherit (pkgs) system;
    config.allowUnfree = true;
  };
in
{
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
    ]
    ++ (with pkgs-stable; [
      wolfssl
      rpcs3
      zed-editor
    ]);
}
