# Configuração de hardware do notebook Dell (i3-4005U, 8 GB DDR3, SSD 120 GB).
# Nota: sistemas de arquivos e swap são gerenciados por disko (disk-config.nix).
# Este arquivo é gerado por 'nixos-generate-config' após a instalação e pode ser
# sobrescrito por futuras invocações.
{ config, lib, pkgs, modulesPath, ... }:

{
  imports =
    [ (modulesPath + "/installer/scan/not-detected.nix")
    ];

  boot.initrd.availableKernelModules = [ "xhci_pci" "ehci_pci" "ahci" "usb_storage" "sd_mod" "sr_mod" "nvme" ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  # fileSystems e swapDevices são intencionalmente omitidos aqui: são definidos
  # em hosts/dell/disk-config.nix pelo módulo disko.

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
