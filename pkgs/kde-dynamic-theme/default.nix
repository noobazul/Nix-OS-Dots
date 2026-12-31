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

# Empacota o daemon de cores dinâmicas Material You e o hook em Python:
# - kde-theme-daemon: wrapper do kde-material-you-colors com os parâmetros
#   usados neste desktop (dark, pywal, Konsole transparente, esquema etc.);
# - kde-theme-refresh: hook executado após gerar o esquema, que aplica o
#   esquema no Plasma e gera CSS de GTK/Vesktop (refresh.py).
let
  # Conjunto de binários disponíveis em runtime (PATH dos wrappers/daemon):
  # ferramentas do KDE, helper de screenshot, glib, util-linux e coreutils.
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

  # A fonte é a pasta deste pacote (refresh.py).
  src = ./.;

  # Não há compilação; apenas instalação de arquivos/scripts.
  dontBuild = true;

  # makeWrapper cria scripts que ajustam PATH sem poluir o ambiente.
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
        runHook preInstall

        # Cria as pastas de binários e scripts internos.
        mkdir -p $out/bin $out/libexec

        # Instala o hook Python em libexec (não precisa ficar no PATH direto).
        install -Dm644 refresh.py $out/libexec/kde-theme-refresh.py
        # Wrapper `kde-theme-refresh`: executa refresh.py com Python 3 e PATH
        # contendo todas as ferramentas de runtime + os scripts deste pacote.
        makeWrapper ${python3}/bin/python3 $out/bin/kde-theme-refresh \
          --add-flags "$out/libexec/kde-theme-refresh.py" \
          --prefix PATH : "${runtimePath}:${placeholder "out"}/bin"

        # plasma-changeicons fica em libexec no pacote do plasma-workspace.
        # Expõe um link simbólico em bin para o hook chamar pelo PATH.
        ln -s ${kdePackages.plasma-workspace}/libexec/plasma-changeicons $out/bin/plasma-changeicons

        # Gera o script do daemon:
        # - ajusta PATH com as ferramentas necessárias;
        # - cria dirs de dados/config do kde-material-you-colors;
        # - executa o kde-material-you-colors com as opções do desktop.
        cat > $out/bin/kde-theme-daemon <<'EOF'
    #!${stdenvNoCC.shell}
    # Sai imediatamente em erro ou variável não definida.
    set -euo pipefail
    # Exporta PATH com helper, plasma, kconfig, glib e bin deste pacote.
    export PATH="${runtimePath}:${placeholder "out"}/bin''${PATH:+:$PATH}"
    # Garante as pastas de dados e configuração do kde-material-you-colors.
    mkdir -p "$HOME/.local/share/kde-material-you-colors" "$HOME/.config/kde-material-you-colors"
    # Inicia o daemon com:
    # --dark/--pywal/--pywaldark -> modo escuro e paleta exportada pelo pywal;
    # --plasma-style-dark -> mantém o Plasma style hyprland-mocha;
    # --konsole-opacity-dark 75 + --konsole-blur -> Konsole translúcido com blur;
    # --scheme-variant 6 / chroma/tone/contrast -> ajuste do Material You;
    # --spec-version 2025 -> versão atual da especificação Material You;
    # --screenshot-delay 6 / --use-startup-delay / --startup-delay 6 ->
    #   espera 6s para capturar o wallpaper (útil para vídeos/animação);
    # --on-change-hook -> executa kde-theme-refresh após gerar novo esquema.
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
        # Torna o daemon executável.
        chmod +x $out/bin/kde-theme-daemon

        runHook postInstall
  '';

  meta = {
    description = "Serviço e hook para tema dinâmico (Material You) no KDE a partir do wallpaper";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
