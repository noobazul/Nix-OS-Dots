# Pacotes e arquivos declarativos do tema Windows 11 KDE + busca Nixpkgs
# (menu Iniciar e KRunner, somente consulta/cópia, nunca instalação).
{
  lib,
  pkgs,
  themePkg,
  themeAssets,
  themeSrc,
}:

let
  themeVersion = "2.0.1";
  themeShare = "${themePkg}/share";
  themeRuntimeBin = "${themePkg}/share/windows-modern/runtime-bin";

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

  # CLI do tema com o preflight corrigido para o NixOS:
  # kwin_wayland tem CAP_SYS_ADMIN (dumpable=0) e /proc/<pid>/maps não é legível
  # pelo próprio usuário, o que fazia o preflight original falhar sempre.
  themeCli = pkgs.runCommand "windows-11-kde-theme-cli-nixos-${themeVersion}" { } ''
    mkdir -p $out/bin
    cp --no-preserve=mode,ownership \
      ${themeSrc}/packaging/windows-11-kde-theme.sh $out/bin/windows-11-kde-theme
    patch -p1 -d $out < ${./patches/cli-nixos-preflight.patch}
    chmod +x $out/bin/windows-11-kde-theme
  '';

  themeCommand = pkgs.writeShellApplication {
    name = "windows-11-kde-theme";
    runtimeInputs = [ pkgs.bash ];
    text = ''
      export WM_RUNTIME_SHARE="${themePkg}/share"
      export PATH="${themeRuntimeBin}:${runtimePath}''${PATH:+:$PATH}"
      exec ${themeCli}/bin/windows-11-kde-theme "$@"
    '';
  };

  # Plasmoid do menu Iniciar com a busca Nixpkgs integrada:
  # copia o applet original do tema e aplica o patch de SearchPage.qml + os
  # três QMLs novos (NixActionChip, NixpkgsResults, NixDetailsView).
  startmenu = pkgs.runCommand "org.kde.windowsmodern.startmenu-nixpkgs-${themeVersion}" { } ''
    mkdir -p $out
    cp -r --no-preserve=mode,ownership \
      ${themeAssets}/share/plasma/plasmoids/org.kde.windowsmodern.startmenu/. $out/
    patch -p1 -d $out < ${./patches/startmenu-searchpage.patch}
    cp --no-preserve=mode,ownership ${./startmenu}/*.qml $out/contents/ui/pages/
  '';

  # Helpers de consulta (índice local TSV + detalhes/opçoes ao vivo do site).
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

  # Compila pt_BR.UTF-8 e en_US.UTF-8 no diretório do usuário (sem root).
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

  # Ativação idempotente no login gráfico: locale, plasmoid e tema escuro.
  sessionSetup = pkgs.writeShellApplication {
    name = "windows-modern-session-setup";
    runtimeInputs = [
      pkgs.bash
      pkgs.coreutils
      pkgs.gnugrep
      pkgs.gnused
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

      # Aponta o applet do menu Iniciar para o plasmoid reproducivel da flake
      # (substitui qualquer copia antiga/nao patcheada deixada pelo instalador).
      APPLET_DIR="$DATA_HOME/plasma/plasmoids/org.kde.windowsmodern.startmenu"
      mkdir -p "$(dirname "$APPLET_DIR")"
      if [ -e "$APPLET_DIR" ] && [ ! -L "$APPLET_DIR" ]; then
        rm -rf "$APPLET_DIR"
      fi
      if [ ! -e "$APPLET_DIR" ]; then
        ln -sfn "${startmenu}" "$APPLET_DIR"
      fi

      # So aplica/sincroniza o tema se ainda nao estiver ativo nesta versao.
      STATUS="$("${themeCommand}/bin/windows-11-kde-theme" status --json 2>/dev/null)"
      ACTIVE="$(printf '%s\n' "$STATUS" | sed -n 's/.*"active"[[:space:]]*:[[:space:]]*\([a-z]*\).*/\1/p' | head -1)"
      VERSION="$(printf '%s\n' "$STATUS" | sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)"
      case "$ACTIVE" in
        true)
          if [ "$VERSION" != "${themeVersion}" ]; then
            "${themeCommand}/bin/windows-11-kde-theme" upgrade >/dev/null 2>&1
          fi
          ;;
        *)
          "${themeCommand}/bin/windows-11-kde-theme" apply --dark --no-layout-reset >/dev/null 2>&1
          ;;
      esac
    '';
  };

  # Exports theme assets into /run/current-system/sw/share (sem conflito de bin).
  # O startmenu NAO e exportado aqui: o `startmenuPkg` fornece a versao patcheada,
  # evitando que o merge de share escolha o SearchPage.qml original do tema.
  themeSharePkg = pkgs.runCommand "windows-modern-theme-share-${themeVersion}" { } ''
    mkdir -p $out/share/plasma/plasmoids
    for entry in ${themeShare}/*; do
      name="$(basename "$entry")"
      if [ "$name" = plasma ]; then
        for pentry in "$entry"/*; do
          pname="$(basename "$pentry")"
          if [ "$pname" = plasmoids ]; then
            for aentry in "$pentry"/*; do
              aname="$(basename "$aentry")"
              if [ "$aname" != org.kde.windowsmodern.startmenu ]; then
                ln -s "$aentry" "$out/share/plasma/plasmoids/$aname"
              fi
            done
          else
            ln -s "$pentry" "$out/share/plasma/$pname"
          fi
        done
      else
        ln -s "$entry" "$out/share/$name"
      fi
    done
  '';

  # Applet do menu Iniciar também disponível no sistema (além do link do usuário).
  startmenuPkg = pkgs.runCommand "windows-modern-startmenu-package-${themeVersion}" { } ''
    mkdir -p $out/share/plasma/plasmoids
    ln -s ${startmenu} $out/share/plasma/plasmoids/org.kde.windowsmodern.startmenu
  '';

in
{
  inherit
    themeCli
    themeCommand
    startmenu
    themeSharePkg
    startmenuPkg
    nixpkgsTools
    krunnerPython
    krunnerScript
    krunnerDesktop
    krunnerDbusService
    localeBuild
    sessionSetup
    themeShare
    themeRuntimeBin
    ;
}
