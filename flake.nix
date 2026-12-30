{
  description = "Teste Duvidoso";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";
    disko = {
      url = "git+https://github.com/nix-community/disko?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel";
    app-manager.url = "github:kem-a/AppManager";
    singularity-desktop.url = "github:mateoalfaro/singularity-flake";
    eac-service = {
      url = "https://modules-cdn.eac-prod.on.epicgames.com/service/linux_x64/easyanticheat_eos_setup";
      flake = false;
    };
    drift = {
      url = "github:CutWire-Studios/Drift";
      # Reuse the system nixpkgs instead of fetching a second copy.
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    iriori = {
      url = "github:irori-app/irori";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-stable,
      ...
    }@inputs:
    let
      mods = ./modules;
      hosts = ./hosts;
    in
    {
      nixosConfigurations.NixOS = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs mods hosts; };
        system = "x86_64-linux";
        modules = [
          (mods + "/samba.nix")
          (hosts + "/desktop/configuration.nix")
        ];
      };

      nixosConfigurations.Dell = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs mods hosts; };
        system = "x86_64-linux";
        modules = [
          inputs.disko.nixosModules.disko
          (mods + "/samba.nix")
          inputs.singularity-desktop.nixosModules.default
          (hosts + "/dell/disk-config.nix")
          (hosts + "/dell/configuration.nix")
        ];
      };

      nixosConfigurations.Server = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs mods hosts; };
        system = "x86_64-linux";
        modules = [
          inputs.disko.nixosModules.disko
          (mods + "/samba.nix")
          (hosts + "/server/disk-config.nix")
          (hosts + "/server/configuration.nix")
        ];
      };

      packages.x86_64-linux =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          screenshotHelper = pkgs.callPackage ./pkgs/kde-material-you-colors-screenshot-helper { };
        in
        {
          kde-theme-hyprland = pkgs.callPackage ./pkgs/kde-theme-hyprland { };
          kwin-hyprland-shortcuts = pkgs.callPackage ./pkgs/kwin-hyprland-shortcuts { };
          kde-material-you-colors-screenshot-helper = screenshotHelper;
          kde-dynamic-theme = pkgs.callPackage ./pkgs/kde-dynamic-theme {
            kde-material-you-colors-screenshot-helper = screenshotHelper;
          };
          plasma-smart-video-wallpaper-reborn =
            pkgs.callPackage ./pkgs/plasma-smart-video-wallpaper-reborn
              { };
          plasma-sysmon-tabs = pkgs.callPackage ./pkgs/plasma-sysmon-tabs { };
        };
    };
}
