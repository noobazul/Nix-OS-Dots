{
  inputs,
  ...
}:

# Módulo agregador do desktop KDE estilo Hyprland.
# Os pacotes ficam em packages.nix e a configuração do usuário (Home Manager +
# plasma-manager) é dividida em módulos menores em ./home/.
{
  imports = [
    ./packages.nix
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";

    users.efraim = {
      imports = [
        inputs.plasma-manager.homeModules.plasma-manager
        ./home/default.nix
        ./home/plasma-defaults.nix
        ./home/panels.nix
        ./home/shortcuts.nix
        ./home/system-config.nix
      ];
    };
  };
}
