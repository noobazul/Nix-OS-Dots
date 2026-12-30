# Pesquisa de pacotes nixpkgs no KRunner + helpers de linha de comando.
# Somente consulta/copia (nix-shell -p, pkgs.<attr>, detalhes/opcoes e site);
# nunca instala pacotes. Portavel para qualquer NixOS com Plasma 6 (KF6):
# nao depende de tema, locale ou hardware.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.nixpkgs-search;
  ns = pkgs.callPackage ../pkgs/nixpkgs-search { };
in
{
  options.services.nixpkgs-search.enable = lib.mkEnableOption "pesquisa de pacotes nixpkgs no KRunner (somente consulta/copia)";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      ns.nixpkgsTools
      ns.krunnerScript
      ns.krunnerDesktop
      ns.krunnerDbusService
    ];
  };
}
