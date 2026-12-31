{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  kdePackages,
  qt6,
}:

# Helper do kde-material-you-colors que tira screenshot da janela do desktop
# via org.kde.KWin.ScreenShot2 (permite extrair cores de wallpapers animados,
# vídeos e slideshows, não só de imagens estáticas).
# O código vem do próprio repositório do kde-material-you-colors (v2.3.0),
# mas compilamos apenas o helper C++/Qt, sem instalar o plasmoid do projeto.
stdenv.mkDerivation rec {
  pname = "kde-material-you-colors-screenshot-helper";
  version = "2.3.0";

  # Código-fonte fixado no GitHub com hash de integridade.
  src = fetchFromGitHub {
    owner = "luisbocanegra";
    repo = "kde-material-you-colors";
    tag = "v${version}";
    hash = "sha256-B0KlFbuiELrZnFoVZ7gBv5xZkd77DfpdXiHlSdQ1bgw=";
  };

  # Ferramentas de build CMake/Ninja + módulos extras do KDE.
  nativeBuildInputs = [
    cmake
    ninja
    kdePackages.extra-cmake-modules
  ];

  # Dependência: apenas Qt6 Base (QDBus/QImage, sem GUI).
  buildInputs = [
    qt6.qtbase
  ];

  # Não precisa wrapQtApps: o helper só usa QDBus/QImage, não abre janela.
  dontWrapQtApps = true;

  # Desliga a instalação do plasmoid (o widget é usado só pelo daemon).
  cmakeFlags = [
    "-DINSTALL_PLASMOID=OFF"
    "-DPACKAGE_PLASMOID=OFF"
  ];

  # O desktop file é o que autoriza o helper no KWin (interfaces D-Bus restritas).
  # X-KDE-DBUS-Restricted-Interfaces libera somente org.kde.KWin.ScreenShot2.
  postInstall = ''
        mkdir -p $out/share/applications
        cat > $out/share/applications/kde-material-you-colors-screenshot-helper.desktop <<EOF
    [Desktop Entry]
    Exec=$out/bin/kde-material-you-colors-screenshot-helper
    Icon=spectacle
    Name=Screenshot Helper
    Comment=KDE Material You Colors desktop screenshot helper
    Categories=Qt;KDE;Utility;
    Type=Application
    StartupNotify=false
    X-KDE-AutostartScript=false
    X-KDE-DBUS-Restricted-Interfaces=org.kde.KWin.ScreenShot2
    EOF
  '';

  meta = {
    description = "Screenshot helper para kde-material-you-colors";
    homepage = "https://github.com/luisbocanegra/kde-material-you-colors";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "kde-material-you-colors-screenshot-helper";
  };
}
