# Idioma e formatacao pt_BR para o Plasma (system-wide + fallback no login).
{ lib, pkgs }:

let
  # Compila pt_BR.UTF-8 e en_US.UTF-8 no diretorio do usuario (sem root).
  localeBuild =
    pkgs.runCommand "pt-br-locale-build"
      {
        nativeBuildInputs = [ pkgs.makeWrapper ];
      }
      ''
        mkdir -p $out/bin
        install -m755 ${./scripts/pt-br-locale-build} $out/bin/pt-br-locale-build
        wrapProgram $out/bin/pt-br-locale-build \
          --prefix PATH : ${
            lib.makeBinPath [
              pkgs.bash
              pkgs.coreutils
              pkgs.gnugrep
              pkgs.gzip
              pkgs.glibc.bin
            ]
          }
      '';

  # Ativacao idempotente no login grafico: locale e traducao do Plasma.
  sessionSetup = pkgs.writeShellApplication {
    name = "pt-br-locale-session-setup";
    runtimeInputs = [
      pkgs.bash
      pkgs.coreutils
      pkgs.gnugrep
      pkgs.glibc.bin
      pkgs.kdePackages.kconfig
    ];
    text = ''
      set +e
      DATA_HOME="''${XDG_DATA_HOME:-$HOME/.local/share}"
      CONFIG_HOME="''${XDG_CONFIG_HOME:-$HOME/.config}"

      # So compila locale local se o sistema ainda nao tiver pt_BR.UTF-8
      # (evita sobrescrever o locale do sistema com outro glibc em outros hosts).
      if ! locale -a 2>/dev/null | grep -qi '^pt_BR\.utf8$'; then
        if [ ! -d "$DATA_HOME/locale/pt_BR.utf8" ]; then
          "${localeBuild}/bin/pt-br-locale-build" >/dev/null 2>&1
        fi
        if [ -d "$DATA_HOME/locale/pt_BR.utf8" ]; then
          LOCPATH="$DATA_HOME/locale''${LOCPATH:+:$LOCPATH}"
          export LOCPATH
        fi
      fi
      LANG="pt_BR.UTF-8"; export LANG
      LANGUAGE="pt_BR:pt"; export LANGUAGE
      unset LC_ALL

      # Traducoes/formatacao do Plasma em pt_BR.
      mkdir -p "$CONFIG_HOME" "$CONFIG_HOME/plasma-workspace/env"
      printf '[Formats]\nLANG=pt_BR.UTF-8\n\n[Translations]\nLANGUAGE=pt_BR:pt\n' \
        > "$CONFIG_HOME/plasma-localerc"
      cat > "$CONFIG_HOME/plasma-workspace/env/91-pt-br-locale.sh" <<'EOF'
      # pt_BR para a sessao Plasma (gerado pela flake)
      if ! locale -a 2>/dev/null | grep -qi '^pt_BR\.utf8$'; then
          if [ -d "$HOME/.local/share/locale/pt_BR.utf8" ]; then
              LOCPATH="$HOME/.local/share/locale''${LOCPATH:+:$LOCPATH}"
              export LOCPATH
          fi
      fi
      LANG=pt_BR.UTF-8
      export LANG
      LANGUAGE=pt_BR:pt
      export LANGUAGE
      unset LC_ALL
      EOF
      kwriteconfig6 --file kdeglobals --group Locale --key Language pt_BR >/dev/null 2>&1
    '';
  };

in
{
  inherit localeBuild sessionSetup;
}
