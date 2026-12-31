{
  lib,
  stdenvNoCC,
}:

# Widget compacto para a barra (CPU/RAM/GPU) com popup em abas detalhadas
# para cada recurso (CPU, RAM e GPU), usando os sensores do ksystemstats.
stdenvNoCC.mkDerivation {
  pname = "plasma-sysmon-tabs";
  version = "1.0.0";

  # A fonte do pacote são os arquivos desta pasta (metadata.json, contents/
  # ui/*.qml e helper.sh).
  src = ./.;

  # Não há compilação; apenas cópia dos arquivos QML/script.
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    # Diretório do plasmoid no standard do Plasma.
    dest=$out/share/plasma/plasmoids/org.efraim.sysmontabs
    mkdir -p $dest/contents/ui $out/bin
    # Metadados do widget (id, nome, ícone, versão mínima do Plasma).
    install -m644 metadata.json $dest/metadata.json
    # Arquivos QML da interface compacta (barra) e do popup com abas.
    install -m644 contents/ui/*.qml $dest/contents/ui/
    # Script helper que coleta processos de CPU/RAM/GPU (colocado no PATH).
    install -m755 helper.sh $out/bin/plasma-sysmon-tabs-helper

    runHook postInstall
  '';

  meta = {
    description = "Monitor de sistema compacto do Plasma com abas detalhadas de CPU, RAM e GPU";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
