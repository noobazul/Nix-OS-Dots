# Pesquisa de pacotes nixpkgs (somente consulta/copia, nunca instala):
# helpers de linha de comando, runner D-Bus do KRunner e registro do plugin.
# Independente de tema/desktop: funciona em qualquer NixOS com Plasma 6 (KF6).
{ lib, pkgs }:

let
  runtimePath = lib.makeBinPath [
    pkgs.bash
    pkgs.coreutils
    pkgs.gnugrep
    pkgs.gawk
    pkgs.gnused
    pkgs.findutils
    pkgs.gzip
    pkgs.python3
    pkgs.nix
    pkgs.xdg-utils
    pkgs.systemd
    pkgs.glibc.bin
    pkgs.kdePackages.qttools
    pkgs.kdePackages.kconfig
  ];

  # Helpers de consulta (indice local TSV + detalhes/opcoes ao vivo do site).
  nixpkgsTools =
    pkgs.runCommand "nixpkgs-search-tools"
      {
        nativeBuildInputs = [ pkgs.makeWrapper ];
      }
      ''
        mkdir -p $out/bin
        for name in nixpkgs-search nixpkgs-copy nixpkgs-open nixpkgs-details; do
          install -m755 ${./scripts}/"$name" $out/bin/"$name"
          wrapProgram $out/bin/"$name" --prefix PATH : ${runtimePath}
        done
      '';

  # Python com dbus-python + PyGObject para o runner D-Bus do KRunner.
  krunnerPython = pkgs.python3.withPackages (ps: [
    ps.dbus-python
    ps.pygobject3
  ]);

  krunnerScript = pkgs.writeShellApplication {
    name = "nixpkgs-krunner";
    runtimeInputs = [ pkgs.bash ];
    text = ''
      export NIXPKGS_HELPERS_DIR="${nixpkgsTools}/bin"
      exec ${krunnerPython}/bin/python3 ${./scripts/nixpkgs-krunner} "$@"
    '';
  };

  krunnerDesktop = pkgs.runCommand "nixpkgs-krunner-desktop" { } ''
    mkdir -p $out/share/krunner/dbusplugins
    cp ${./files/nixpkgs.desktop} $out/share/krunner/dbusplugins/nixpkgs.desktop
  '';

  krunnerDbusService = pkgs.runCommand "org.kde.runners.nixpkgs-service" { } ''
    mkdir -p $out/share/dbus-1/services
    substitute ${./files/org.kde.runners.nixpkgs.service} \
      $out/share/dbus-1/services/org.kde.runners.nixpkgs.service \
      --subst-var-by KRUNNER "${krunnerScript}/bin/nixpkgs-krunner"
  '';

in
{
  inherit
    nixpkgsTools
    krunnerPython
    krunnerScript
    krunnerDesktop
    krunnerDbusService
    ;
}
