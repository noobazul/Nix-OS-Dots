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

stdenv.mkDerivation rec {
  pname = "plasma-smart-video-wallpaper-reborn";
  version = "2.18.0";

  src = fetchFromGitHub {
    owner = "luisbocanegra";
    repo = "plasma-smart-video-wallpaper-reborn";
    tag = "v${version}";
    hash = "sha256-X0MaX9XQVoXpI4/uKmZfIjUDNYebpd/r6CMxsh2ONgs=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    gettext
    kdePackages.extra-cmake-modules
  ];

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
