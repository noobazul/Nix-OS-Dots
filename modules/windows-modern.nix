# Tema Windows 11 (modo escuro) + pesquisa Nixpkgs no Menu Iniciar e no KRunner
# + idioma pt_BR para o host dell. Somente consulta/cópia de pacotes: nunca instala.
{
  lib,
  pkgs,
  inputs,
  ...
}:

let
  themePkg = inputs.windows-11-kde-theme.packages.${pkgs.system}.windows-11-kde-theme;
  themeAssets = inputs.windows-11-kde-theme.packages.${pkgs.system}.theme;
  themeSrc = inputs.windows-11-kde-theme.outPath;
  wm = pkgs.callPackage ../pkgs/windows-modern/default.nix {
    inherit themePkg themeAssets themeSrc;
  };
in
{
  # Traduções KDE em pt_BR (defaultLocale fica em hosts/dell/configuration.nix).
  environment.sessionVariables.LANGUAGE = "pt_BR:pt";

  environment.systemPackages = [
    wm.themeCommand
    wm.themeSharePkg
    wm.startmenuPkg
    wm.nixpkgsTools
    wm.krunnerScript
    wm.krunnerDesktop
    wm.krunnerDbusService
    wm.localeBuild
  ];

  # Ativação idempotente no login gráfico: locale, plasmoid e tema escuro.
  systemd.user.services.windows-modern-session-setup = {
    description = "Windows 11 KDE theme, pt_BR locale and Nixpkgs search setup";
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
