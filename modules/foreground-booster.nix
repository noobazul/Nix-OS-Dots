{ config, pkgs, lib, ... }:

let
  # dmemcg-booster: serviço systemd que habilita e configura os controladores
  # de cgroup de memória de dispositivo DRM (dmem) na hierarquia do systemd.
  # Isso ativa a lógica de proteção de VRAM do kernel, garantindo que aplicações
  # em primeiro plano (jogos) tenham prioridade na VRAM e processos em segundo
  # plano (navegadores, etc.) sejam removidos primeiro sob pressão de VRAM.
  #
  # Fonte: https://gitlab.steamos.cloud/holo/dmemcg-booster (tag v0.1.3)
  dmemcg-booster = pkgs.rustPlatform.buildRustPackage rec {
    pname = "dmemcg-booster";
    version = "0.1.3";

    src = pkgs.fetchgit {
      url = "https://gitlab.steamos.cloud/holo/dmemcg-booster.git";
      rev = "0.1.3";
      sha256 = "sha256-JDT+JKxgaETinIHiP0Pqb7fPNrvcI6AQu90nmoA/YuI=";
    };

    # O cargoHash precisa ser obtido na primeira build. O Nix vai reportar
    # o valor correto na mensagem de erro. Substitua o valor abaixo pelo
    # hash real reportado pelo nix.
    cargoHash = "sha256-NHK4734Jvi4RJieGn0RjYU0PzQFqaE4exHG77dmukig=";

    nativeBuildInputs = [ pkgs.cargo pkgs.dbus pkgs.libdrm pkgs.systemd pkgs.pkg-config ];
    buildInputs = [ pkgs.dbus pkgs.libdrm pkgs.systemd ];
    # garante que o pkg-config encontre as bibliotecas do sistema
    preBuild = ''
      export PKG_CONFIG_PATH="${pkgs.dbus.dev}/lib/pkgconfig:${pkgs.libdrm}/lib/pkgconfig:${pkgs.systemd}/lib/pkgconfig"
    '';
  };

  # plasma-foreground-booster-dmemcg: integra com KDE Plasma para rastrear a
  # janela focada/em primeiro plano e atribuir dinamicamente a maior prioridade
  # de VRAM a ela.
  #
  # Fonte: https://github.com/pixelcluster/kcgroups (tags kcgroups-dmemcg-experimental-0.2 e booster-dmemcg-experimental-0.2)
  plasma-foreground-booster-dmemcg = pkgs.stdenv.mkDerivation rec {
    pname = "plasma-foreground-booster-dmemcg";
    version = "0.2";

    src = pkgs.fetchFromGitHub {
      owner = "pixelcluster";
      repo = "kcgroups";
      rev = "kcgroups-dmemcg-experimental-0.2";
      sha256 = "fc231c52a9a0b135870b73ce51849a64ea84f80eb8f921c0c0d85af8e12fde28";
    };

    srcBooster = pkgs.fetchFromGitHub {
      owner = "pixelcluster";
      repo = "kcgroups";
      rev = "booster-dmemcg-experimental-0.2";
      sha256 = "b289024bb331d2700caf4f315d5be822af022e267f82c1903a3f7b0c09733e79";
    };

    nativeBuildInputs = [
      pkgs.cmake
      pkgs.extra-cmake-modules
      pkgs.git
      pkgs.pkg-config
    ];

    buildInputs = with pkgs.kdePackages; [
      qt6-base
      kconfig
      kdbusaddons
      kwindowsystem
      plasma-workspace
    ];

    buildPhase = ''
      mkdir -p kcgroups-build kcgroups-install plasma-foreground-booster-build
      cd kcgroups-build
      cmake $src \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DCMAKE_BUILD_TYPE=RelWithDebInfo \
        -DBUILD_WITH_QT6=ON
      make
      # O plasma-foreground-booster precisa de uma instalação do kcgroups para
      # construir. Instalamos em um diretório temporário dentro da área de build.
      make DESTDIR="../kcgroups-install" install
      cd ../plasma-foreground-booster-build
      CMAKE_PREFIX_PATH=../kcgroups-install/usr \
      cmake $srcBooster \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DBUILD_TESTING=OFF \
        -DCMAKE_BUILD_TYPE=RelWithDebInfo
      make
    '';

    installPhase = ''
      cd plasma-foreground-booster-build
      make DESTDIR=$out install
    '';
  };
in
{
  # =========================================================================
  # Foreground Booster (dmemcg) — Priorização de VRAM para jogos
  # =========================================================================

  # Serviço systemd de usuário: rastreia janela focada e atribui prioridade de VRAM
  # (serviço do sistema omitido: já falha ao conectar no D-Bus sem $DISPLAY,
  # e os controladores dmem cgroup já existem no kernel)
  systemd.user.services.dmemcg-booster = {
    description = "DRM memory cgroup booster (user)";
    after = [ "graphical-session.target" ];
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${dmemcg-booster}/bin/dmemcg-booster --user";
    };
  };
}
