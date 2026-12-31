{
  # SSDs extras montados sob demanda; os discos raiz/boot/swap estão em
  # hardware-configuration.nix (gerado por nixos-generate-config).
  # x-systemd.automount monta sob demanda; x-gvfs-show exibe no Dolphin.

  # SSD Btrfs extra: montado em /mnt/ssd-btrfs quando acessado.
  fileSystems."/mnt/ssd-btrfs" = {
    # Identificador estável do disco (UUID da partição).
    device = "/dev/disk/by-uuid/6a44298f-c45c-41db-af5f-4106aac481ee";
    fsType = "btrfs";
    options = [
      # Não impede o boot se o disco estiver ausente.
      "nofail"
      # Monta automaticamente apenas quando o caminho é acessado.
      "x-systemd.automount"
      # Desiste de esperar o dispositivo após 5 segundos.
      "x-systemd.device-timeout=5"
      # Mostra o ponto de montagem na barra lateral do Dolphin.
      "x-gvfs-show"
      # Compressão transparente zstd para novos arquivos/gravações.
      "compress=zstd"
    ];
  };

  # SSD ext4 extra: montado em /mnt/ssd-ext4 quando acessado.
  fileSystems."/mnt/ssd-ext4" = {
    # Identificador estável da partição formatada em ext4.
    device = "/dev/disk/by-uuid/0c743f6f-b22f-471e-aa37-b636c1914a5c";
    fsType = "ext4";
    options = [
      # Não impede o boot se o disco estiver ausente.
      "nofail"
      # Montagem sob demanda via automount do systemd.
      "x-systemd.automount"
      # Timeout curto para não travar o boot.
      "x-systemd.device-timeout=5"
      # Aparece na barra lateral do Dolphin.
      "x-gvfs-show"
    ];
  };
}
