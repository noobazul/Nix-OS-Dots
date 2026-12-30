# Tema Windows 11 KDE (modo escuro) + patch do menu Iniciar com a busca Nixpkgs.
# A pesquisa de pacotes fica no modulo independente modules/nixpkgs-search.nix;
# este modulo o importa porque o patch do menu Iniciar depende dos helpers.
{
  lib,
  pkgs,
  inputs,
  ...
}:

let
  system = pkgs.stdenv.hostPlatform.system;
  themePkg = inputs.windows-11-kde-theme.packages.${system}.windows-11-kde-theme;
  themeAssets = inputs.windows-11-kde-theme.packages.${system}.theme;
  themeSrc = inputs.windows-11-kde-theme.outPath;
  wm = pkgs.callPackage ../pkgs/windows-modern/default.nix {
    inherit themePkg themeAssets themeSrc;
  };
in
{
  imports = [ ./nixpkgs-search.nix ];

  # O menu Iniciar patcheado usa os helpers do modulo de pesquisa.
  services.nixpkgs-search.enable = lib.mkDefault true;

  environment.systemPackages = [
    wm.themeCommand
    wm.themeSharePkg
    wm.startmenuPkg
  ];

  # Ativacao idempotente no login grafico: plasmoid patcheado e tema escuro.
  systemd.user.services.windows-modern-session-setup = {
    description = "Windows 11 KDE theme and Nixpkgs start menu setup";
    after = [ "graphical-session-pre.target" ];
    wants = [ "graphical-session-pre.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${wm.sessionSetup}/bin/windows-modern-session-setup";
    };
  };
}
