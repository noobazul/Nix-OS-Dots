{
  lib,
  stdenvNoCC,
  python3,
  makeWrapper,
  kde-material-you-colors,
  kde-material-you-colors-screenshot-helper,
  kdePackages,
  glib,
  util-linux,
  coreutils,
}:

let
  runtimePath = lib.makeBinPath [
    kde-material-you-colors
    kde-material-you-colors-screenshot-helper
    kdePackages.plasma-workspace
    kdePackages.kconfig
    glib
    util-linux
    coreutils
    python3
  ];
in
stdenvNoCC.mkDerivation {
  pname = "kde-dynamic-theme";
  version = "1.0.0";

  src = ./.;

  dontBuild = true;

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
        runHook preInstall

        mkdir -p $out/bin $out/libexec

        install -Dm644 refresh.py $out/libexec/kde-theme-refresh.py
        makeWrapper ${python3}/bin/python3 $out/bin/kde-theme-refresh \
          --add-flags "$out/libexec/kde-theme-refresh.py" \
          --prefix PATH : "${runtimePath}:${placeholder "out"}/bin"

        # plasma-changeicons fica em libexec no pacote do plasma-workspace.
        ln -s ${kdePackages.plasma-workspace}/libexec/plasma-changeicons $out/bin/plasma-changeicons

        cat > $out/bin/kde-theme-daemon <<'EOF'
    #!${stdenvNoCC.shell}
    set -euo pipefail
    export PATH="${runtimePath}:${placeholder "out"}/bin''${PATH:+:$PATH}"
    mkdir -p "$HOME/.local/share/kde-material-you-colors" "$HOME/.config/kde-material-you-colors"
    exec ${kde-material-you-colors}/bin/kde-material-you-colors \
      --dark \
      --pywal \
      --pywaldark \
      --plasma-style-dark hyprland-mocha \
      --konsole-opacity-dark 75 \
      --konsole-blur \
      --scheme-variant 6 \
      --chroma-multiplier 1.15 \
      --tone-multiplier 1.0 \
      --frame-contrast 0.2 \
      --contrast-level 0 \
      --spec-version 2025 \
      --main-loop-delay 1 \
      --screenshot-delay 6 \
      --use-startup-delay \
      --startup-delay 6 \
      --on-change-hook "${placeholder "out"}/bin/kde-theme-refresh"
    EOF
        chmod +x $out/bin/kde-theme-daemon

        runHook postInstall
  '';

  meta = {
    description = "Serviço e hook para tema dinâmico (Material You) no KDE a partir do wallpaper";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
