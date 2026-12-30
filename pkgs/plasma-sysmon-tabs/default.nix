{
  lib,
  stdenvNoCC,
}:

# Widget compacto para a barra (CPU/RAM/GPU) com popup em abas detalhadas
# para cada recurso (CPU, RAM e GPU), usando os sensores do ksystemstats.
stdenvNoCC.mkDerivation {
  pname = "plasma-sysmon-tabs";
  version = "1.0.0";

  src = ./.;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    dest=$out/share/plasma/plasmoids/org.efraim.sysmontabs
    mkdir -p $dest/contents/ui $out/bin
    install -m644 metadata.json $dest/metadata.json
    install -m644 contents/ui/*.qml $dest/contents/ui/
    install -m755 helper.sh $out/bin/plasma-sysmon-tabs-helper

    runHook postInstall
  '';

  meta = {
    description = "Monitor de sistema compacto do Plasma com abas detalhadas de CPU, RAM e GPU";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
