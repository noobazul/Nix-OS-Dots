{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  cachyos = pkgs.cachyosKernels;
  esp = config.boot.loader.efi.efiSysMountPoint;
  pkiBundle = "/var/lib/sbctl";

  eacCaDer = "${cachyos.cachyos-eac-signing-key}/cachyos-eac-ca.der";
  eacCaCrt =
    pkgs.runCommand "cachyos-eac-ca.crt"
      {
        nativeBuildInputs = [ pkgs.openssl ];
      }
      ''
        openssl x509 -inform DER -in "${eacCaDer}" -out "$out"
      '';

  eacService = pkgs.stdenv.mkDerivation {
    pname = "easyanticheat-eos-service";
    version = inputs.eac-service.lastModifiedDate or "unstable";
    src = inputs.eac-service;

    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    buildInputs = [
      pkgs.systemdLibs
      pkgs.stdenv.cc.cc.lib
    ];

    dontUnpack = true;
    dontStrip = true;

    installPhase = ''
      install -Dm755 "$src" "$out/bin/easyanticheat_eos"
    '';
  };

  eacEnroll = pkgs.writeShellApplication {
    name = "eac-enroll";
    runtimeInputs = with pkgs; [
      coreutils
      sbctl
    ];
    text = ''
      if [ "$(id -u)" -ne 0 ]; then
        echo "Error: run eac-enroll with sudo." >&2
        exit 1
      fi

      install -Dm644 "${eacCaDer}" "${pkiBundle}/keys/custom/db/cachyos-eac-ca.der"

      if [ ! -f "${pkiBundle}/keys/KEK/KEK.key" ] || [ ! -f "${pkiBundle}/keys/db/db.key" ]; then
        echo "Error: sbctl keys not found in ${pkiBundle}." >&2
        echo "Put Secure Boot in Setup Mode in BIOS, run 'sudo sbctl create-keys' and 'sudo sbctl enroll-keys --microsoft', then re-run 'sudo eac-enroll'." >&2
        exit 1
      fi

      echo "==> Enrolling CachyOS EAC CA into UEFI Secure Boot db..."
      sbctl enroll-keys --append --partial db --custom --ignore-immutable
      echo "[ OK ] Done. Verify with: sudo sbctl list-enrolled-keys"
    '';
  };

  eacStatus = pkgs.writeShellApplication {
    name = "eac-status";
    bashOptions = [
      "nounset"
      "pipefail"
    ];
    runtimeInputs = with pkgs; [
      coreutils
      gnugrep
      sbctl
      sbsigntool
      systemd
      tpm2-tools
    ];
    text = ''
      if [ "$(id -u)" -ne 0 ]; then
        echo "Error: run eac-status with sudo." >&2
        exit 1
      fi

      echo "==> Kernel: $(uname -r)"
      echo "==> Secure Boot:"
      sbctl status || true

      echo "==> Lockdown / LSM / kexec / module sig:"
      printf '  lockdown: %s\n' "$(cat /sys/kernel/security/lockdown 2>/dev/null || echo unavailable)"
      printf '  lsm:      %s\n' "$(cat /sys/kernel/security/lsm 2>/dev/null || echo unavailable)"
      printf '  kexec_disabled: %s\n' "$(cat /proc/sys/kernel/kexec_load_disabled 2>/dev/null || echo unavailable)"
      printf '  sig_enforce:    %s\n' "$(cat /sys/module/module/parameters/sig_enforce 2>/dev/null || echo unavailable)"

      echo "==> TPM 2.0 SHA-256 PCRs:"
      tpm2_pcrread sha256:0,7 2>/dev/null || echo "  tpm2_pcrread failed"

      echo "==> systemd-boot signature:"
      sbverify --cert "${eacCaCrt}" "${esp}/EFI/systemd/systemd-bootx64.efi" 2>&1 || true

      echo "==> Easy Anti-Cheat socket:"
      systemctl is-enabled easyanticheat_eos.socket || true
      systemctl is-active easyanticheat_eos.socket || true
    '';
  };
in
{
  nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];

  boot = {
    kernelPackages = cachyos.linuxPackages-cachyos-eac;
    kernelParams = [
  "lockdown=integrity"
  "iommu.passthrough=0"
  "intel_iommu=on"
  "module.sig_enforce=1"
  "sysctl.kernel.kexec_load_disabled=1"
    ];
  };

  # Replace systemd-boot EFI binary with CachyOS pre-signed systemd-boot
  systemd.package = cachyos.systemd-with-signed-bootloader;

  security.lsm = lib.mkForce [
    "landlock"
    "lockdown"
    "yama"
    "integrity"
    "bpf"
  ];

  environment.systemPackages = with pkgs; [
    (epic-games-launcher.override {
      extraEnv.LD_PRELOAD = "libgamemodeauto.so.0";
    })
    sbctl
    sbsigntool
    tpm2-tools
    eacEnroll
    eacStatus
  ];

  systemd.tmpfiles.rules = [
    "d /var/lib/easyanticheat_eos 0755 root root -"
    "d /var/lib/easyanticheat_eos/authorizedusers 0755 root root -"
    "f /var/lib/easyanticheat_eos/authorizedusers/1001 0644 root root -"
    "d ${pkiBundle}/keys/custom/db 0755 root root -"
    "L+ ${pkiBundle}/keys/custom/db/cachyos-eac-ca.der - - - - ${eacCaDer}"
  ];

  systemd.sockets.easyanticheat_eos = {
    description = "Easy Anti-Cheat (Epic Online Services) - starts the anti-cheat service when a protected game launches";
    documentation = [ "https://easy.ac" ];
    wantedBy = [ "sockets.target" ];
    unitConfig.ConditionKernelCommandLine = "lockdown=integrity";
    socketConfig.ListenSequentialPacket = "@easyanticheat_eos";
  };

  systemd.services.easyanticheat_eos = {
    description = "Easy Anti-Cheat (Epic Online Services)";
    documentation = [ "https://easy.ac" ];
    requires = [ "easyanticheat_eos.socket" ];
    unitConfig = {
      StartLimitIntervalSec = 10;
      StartLimitBurst = 20;
    };
    serviceConfig = {
      ExecStart = "${eacService}/bin/easyanticheat_eos";
      Type = "notify";
      NotifyAccess = "main";
      NonBlocking = true;
      TimeoutStartSec = 10;
      Environment = "EAC_MODE_SERVICE=1";
    };
  };
}
