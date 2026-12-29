# Idioma e formatacao pt_BR (portugues brasileiro) para o Plasma.
# O locale system-wide e compilado pelo NixOS; o servico de sessao cobre
# sessoes iniciadas antes do rebuild e grava plasma-localerc/kdeglobals.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.pt-br-locale;
  loc = pkgs.callPackage ../pkgs/pt-br-locale { };
in
{
  options.services.pt-br-locale.enable = lib.mkEnableOption "idioma e formatacao pt_BR para o Plasma";

  config = lib.mkIf cfg.enable {
    i18n.defaultLocale = lib.mkDefault "pt_BR.UTF-8";
    i18n.supportedLocales = lib.mkDefault [
      "pt_BR.UTF-8/UTF-8"
      "en_US.UTF-8/UTF-8"
    ];
    environment.sessionVariables.LANGUAGE = lib.mkDefault "pt_BR:pt";

    environment.systemPackages = [ loc.localeBuild ];

    systemd.user.services.pt-br-locale-session-setup = {
      description = "pt_BR locale and Plasma translations";
      after = [ "graphical-session-pre.target" ];
      wants = [ "graphical-session-pre.target" ];
      wantedBy = [ "graphical-session.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${loc.sessionSetup}/bin/pt-br-locale-session-setup";
      };
    };
  };
}
