# Tema Windows 11 KDE (modo escuro) + patch do menu Iniciar com a busca Nixpkgs.
# A busca em si (helpers e KRunner) fica em pkgs/nixpkgs-search e e ativada
# pelo modulo modules/nixpkgs-search.nix.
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
  # kwin_wayland tem CAP_SYS_ADMIN (dumpable=0) e /proc/<pid>/maps nao e legivel
  # pelo proprio usuario, o que fazia o preflight original falhar sempre.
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
  # tres QMLs novos (NixActionChip, NixpkgsResults, NixDetailsView).
  startmenu = pkgs.runCommand "org.kde.windowsmodern.startmenu-nixpkgs-${themeVersion}" { } ''
    mkdir -p $out
    cp -r --no-preserve=mode,ownership \
      ${themeAssets}/share/plasma/plasmoids/org.kde.windowsmodern.startmenu/. $out/
    patch -p1 -d $out < ${./patches/startmenu-searchpage.patch}
    cp --no-preserve=mode,ownership ${./startmenu}/*.qml $out/contents/ui/pages/
  '';

  # Ativacao idempotente no login grafico: link do plasmoid e tema escuro.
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

  # Applet do menu Iniciar tambem disponivel no sistema (alem do link do usuario).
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
    sessionSetup
    themeShare
    themeRuntimeBin
    ;
}
