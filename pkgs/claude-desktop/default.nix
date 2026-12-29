{ lib
, stdenv
, fetchurl
, dpkg
, autoPatchelfHook
, glib
, gtk3
, libnotify
, nss
, nspr
, libsecret
, libdrm
, mesa
, libglvnd
, libxcb
, libxkbcommon
, udev
, alsa-lib
, atk
, at-spi2-core
, cups
, dbus
, cairo
, pango
, expat
, libX11
, libXcomposite
, libXdamage
, libXext
, libXfixes
, libXrandr
, libXtst
, libuuid
, libXi
, libXcursor
, libXrender
, libXScrnSaver
, libxshmfence
, libxkbfile
}:

let
  source = builtins.fromJSON (builtins.readFile ./sources.json);
in
stdenv.mkDerivation {
  pname = "claude-desktop";
  version = source.version;

  src = fetchurl {
    url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${source.version}_amd64.deb";
    sha256 = source.sha256;
  };

  nativeBuildInputs = [ dpkg autoPatchelfHook ];
  buildInputs = [
    stdenv.cc.cc.lib
    glib gtk3 libnotify nss nspr libsecret libdrm mesa libglvnd libxcb libxkbcommon
    udev alsa-lib atk at-spi2-core cups dbus cairo pango expat libX11
    libXcomposite libXdamage libXext libXfixes libXrandr libXtst libuuid
    libXi libXcursor libXrender libXScrnSaver libxshmfence libxkbfile
  ];

  unpackPhase = "true";
  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    dpkg-deb --fsys-tarfile "$src" | tar --no-same-owner --no-same-permissions -xf - -C "$out"
    mkdir -p "$out/bin"
    ln -s "$out/usr/bin/claude-desktop" "$out/bin/claude-desktop"
    chmod 0755 "$out/usr/lib/claude-desktop/chrome-sandbox"
    runHook postInstall
  '';

  meta = {
    description = "Claude Desktop for Linux";
    homepage = "https://claude.com/download";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "claude-desktop";
  };
}
