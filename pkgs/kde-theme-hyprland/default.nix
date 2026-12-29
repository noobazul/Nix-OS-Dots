{
  lib,
  stdenvNoCC,
  darkly,
}:

# Tema "Hyprland Mocha" para KDE Plasma 6.
#
# Junta:
#  - esquema de cores Catppuccin Mocha com canais alpha (transparência);
#  - Plasma style derivado do Darkly com blur-behind ativado;
#  - Global Theme (look-and-feel) que aponta para Darkly + Papirus + Bibata.
stdenvNoCC.mkDerivation {
  pname = "kde-theme-hyprland-mocha";
  version = "1.0.0";

  src = ./.;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    # Plasma style: cópia do Darkly com blur atrás das superfícies translúcidas.
    themeDir=$out/share/plasma/desktoptheme/hyprland-mocha
    mkdir -p $out/share/plasma/desktoptheme
    cp -r ${darkly}/share/plasma/desktoptheme/darkly $themeDir
    chmod -R u+w $themeDir
    cat > $themeDir/plasmarc <<'PLASMARC'
[BlurBehindEffect]
enabled=true

[Settings]
FallbackTheme=breeze-dark

[AdaptiveTransparency]
enabled=false
PLASMARC
    substituteInPlace $themeDir/metadata.json \
      --replace-fail '"Id": "darkly"' '"Id": "hyprland-mocha"' \
      --replace-fail '"Name": "Darkly"' '"Name": "Hyprland Mocha"'

    # Painéis/dock e popups com cantos maiores (estilo DankShell).
    install -Dm644 plasma-backgrounds/panel-background.svg \
      $themeDir/widgets/panel-background.svg
    install -Dm644 plasma-backgrounds/dialog-background.svg \
      $themeDir/dialogs/background.svg
    install -Dm644 plasma-backgrounds/dialog-background.svg \
      $themeDir/widgets/tooltip.svg

    # Esquema de cores com transparência.
    install -Dm644 colors/HyprlandMocha.colors \
      $out/share/color-schemes/HyprlandMocha.colors

    # Global Theme.
    mkdir -p $out/share/plasma/look-and-feel
    cp -r look-and-feel/org.efraim.hyprlandmocha.desktop \
      $out/share/plasma/look-and-feel/

    runHook postInstall
  '';

  meta = {
    description = "Tema escuro translúcido inspirado no Hyprland (Catppuccin Mocha) para KDE Plasma 6";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
