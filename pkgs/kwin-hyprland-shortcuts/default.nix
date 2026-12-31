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

  # A fonte são metadata.json e contents/ui/main.qml desta pasta.
  src = ./.;

  # Script QML declarativo; não há etapa de build.
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    # O KWin procura scripts em share/kwin/scripts/<id-do-script>.
    dest=$out/share/kwin/scripts/hyprlandshortcuts
    mkdir -p $dest/contents/ui
    # Metadados exigidos pelo KWin (API declarativescript, id hyprlandshortcuts).
    install -Dm644 metadata.json $dest/metadata.json
    # Implementação QML dos atalhos HyprlandMoveWindowToDesktop1..5.
    install -Dm644 contents/ui/main.qml $dest/contents/ui/main.qml

    runHook postInstall
  '';

  meta = {
    description = "Atalhos de workspace estilo Hyprland para KWin 6";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
