{ ... }:

{
  # Particionamento declarativo do SSD de 120 GB do notebook Dell (i3-4005U).
  # Usa disko: GPT + EFI (FAT32) + Btrfs no restante com compressão zstd.
  # Não há partição de swap dedicada: o swap fica no zram (RAM comprimida), poupando o SSD.
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/nvme0n1"; # Altere para /dev/sda se o seu SSD não for NVMe

    content = {
      type = "gpt";

      partitions = {
        efiboot = {
          size = "2G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "fmask=0077" "dmask=0077" ];
          };
        };

        root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "btrfs";
            # Opções de montagem otimizadas para SSD: noatime + compressão zstd + descarte assíncrono.
            mountOptions = [ "noatime" "compress=zstd" "discard=async" ];
            mountpoint = "/";
          };
        };
      };
    };
  };
}

