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

  # A fonte do pacote são os arquivos desta pasta (colors/, plasma-backgrounds/,
  # look-and-feel/).
  src = ./.;

  # Pacote só copia arquivos, sem compilação.
  dontBuild = true;

  installPhase = ''
        runHook preInstall

        # Plasma style: cópia do Darkly com blur atrás das superfícies translúcidas.
        themeDir=$out/share/plasma/desktoptheme/hyprland-mocha
        mkdir -p $out/share/plasma/desktoptheme
        cp -r ${darkly}/share/plasma/desktoptheme/darkly $themeDir
        # O store do Nix é somente leitura; libera escrita para editar o tema copiado.
        chmod -R u+w $themeDir
        # Configurações do Plasma style:
        # - habilita BlurBehindEffect nas superfícies;
        # - usa breeze-dark como fallback para elementos faltantes;
        # - desliga transparência adaptativa (mantém as opacidades do tema).
        cat > $themeDir/plasmarc <<'PLASMARC'
    [BlurBehindEffect]
    enabled=true

    [Settings]
    FallbackTheme=breeze-dark

    [AdaptiveTransparency]
    enabled=false
    PLASMARC
        # Renomeia o tema de Darkly para Hyprland Mocha no metadata.json.
        substituteInPlace $themeDir/metadata.json \
          --replace-fail '"Id": "darkly"' '"Id": "hyprland-mocha"' \
          --replace-fail '"Name": "Darkly"' '"Name": "Hyprland Mocha"'

        # Painéis/dock e popups com cantos maiores (estilo DankShell).
        # Substitui os SVGs de fundo do painel, dos diálogos e dos tooltips.
        install -Dm644 plasma-backgrounds/panel-background.svg \
          $themeDir/widgets/panel-background.svg
        install -Dm644 plasma-backgrounds/dialog-background.svg \
          $themeDir/dialogs/background.svg
        install -Dm644 plasma-backgrounds/dialog-background.svg \
          $themeDir/widgets/tooltip.svg

        # Esquema de cores com transparência.
        install -Dm644 colors/HyprlandMocha.colors \
          $out/share/color-schemes/HyprlandMocha.colors

        # Global Theme (aparece em Configurações do Sistema -> Aparência global).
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
