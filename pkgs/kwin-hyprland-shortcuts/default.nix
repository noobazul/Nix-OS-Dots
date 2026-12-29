{
  lib,
  stdenvNoCC,
}:

# Script do KWin com atalhos estilo Hyprland.
# O "Window to Desktop N" nativo do KWin move a janela, mas não troca para
# o workspace de destino; aqui replicamos o comportamento "movetoworkspace"
# do Hyprland: move a janela ativa e passa a exibi-la no workspace destino.
stdenvNoCC.mkDerivation {
  pname = "kwin-hyprland-shortcuts";
  version = "1.0.0";

  src = ./.;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    dest=$out/share/kwin/scripts/hyprlandshortcuts
    mkdir -p $dest/contents/ui
    install -Dm644 metadata.json $dest/metadata.json
    install -Dm644 contents/ui/main.qml $dest/contents/ui/main.qml

    runHook postInstall
  '';

  meta = {
    description = "Atalhos de workspace estilo Hyprland para KWin 6";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
