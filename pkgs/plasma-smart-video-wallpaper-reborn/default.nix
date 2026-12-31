{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  gettext,
  kdePackages,
  qt6,
}:

# Plugin Smart Video Wallpaper Reborn para Plasma 6: permite escolher um vídeo
# (ou imagem) como wallpaper na tela de configuração do Plasma, inclusive na
# tela de bloqueio. Empacotado na versão 2.18.0.
stdenv.mkDerivation rec {
  pname = "plasma-smart-video-wallpaper-reborn";
  version = "2.18.0";

  # Código-fonte oficial fixado no GitHub com hash de integridade.
  src = fetchFromGitHub {
    owner = "luisbocanegra";
    repo = "plasma-smart-video-wallpaper-reborn";
    tag = "v${version}";
    hash = "sha256-X0MaX9XQVoXpI4/uKmZfIjUDNYebpd/r6CMxsh2ONgs=";
  };

  # Ferramentas de build CMake/Ninja, traduções (gettext) e módulos KDE.
  nativeBuildInputs = [
    cmake
    ninja
    gettext
    kdePackages.extra-cmake-modules
  ];

  # Dependências do plugin: i18n, KCM, libplasma e Qt6 QML.
  buildInputs = [
    kdePackages.ki18n
    kdePackages.kcmutils
    kdePackages.knighttime
    kdePackages.libplasma
    qt6.qtbase
    qt6.qtdeclarative
  ];

  # Plugin QML/C++; não é executável que precise de wrapper.
  dontWrapQtApps = true;

  # Compila o plugin e instala o wallpaper no sistema; não empacota o KCM
  # separado (PACKAGE_WALLPAPER=OFF) para não duplicar pacotes.
  cmakeFlags = [
    "-DBUILD_PLUGIN=ON"
    "-DINSTALL_WALLPAPER=ON"
    "-DPACKAGE_WALLPAPER=OFF"
  ];

  meta = {
    description = "Wallpaper dinâmico do Plasma 6 para reproduzir vídeos (desktop e tela de bloqueio)";
    homepage = "https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
}
