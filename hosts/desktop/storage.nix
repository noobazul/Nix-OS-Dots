{
  # SSDs extras montados sob demanda; os discos raiz/boot/swap estão em
  # hardware-configuration.nix (gerado por nixos-generate-config).
  # x-systemd.automount monta sob demanda; x-gvfs-show exibe no Dolphin.
  fileSystems."/mnt/ssd-btrfs" = {
    device = "/dev/disk/by-uuid/6a44298f-c45c-41db-af5f-4106aac481ee";
    fsType = "btrfs";
    options = [
      "nofail"
      "x-systemd.automount"
      "x-systemd.device-timeout=5"
      "x-gvfs-show"
    ];
  };

  fileSystems."/mnt/ssd-ext4" = {
    device = "/dev/disk/by-uuid/0c743f6f-b22f-471e-aa37-b636c1914a5c";
    fsType = "ext4";
    options = [
      "nofail"
      "x-systemd.automount"
      "x-systemd.device-timeout=5"
      "x-gvfs-show"
    ];
  };
}
