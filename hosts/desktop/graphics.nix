{ config, pkgs, ... }:

# Configuração de vídeo/NVIDIA do desktop:
# - driver proprietário em modo open com KMS/modesetting
# - gerenciamento de energia e preservação da VRAM no suspend/resume
# - variáveis de aceleração para Wayland, VA-API e GLX
# - suporte 32-bit e NVIDIA Container Toolkit
{
  # Módulos do kernel carregados no initrd para o framebuffer/KMS da NVIDIA
  # funcionar já durante o boot (inclui UVM para CUDA).
  boot.initrd.availableKernelModules = [
    "nvidia_drm"
    "nvidia_modeset"
    "nvidia"
    "nvidia_uvm"
  ];

  # Usa o driver proprietário da NVIDIA para o servidor gráfico.
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    # Habilita KMS (modesetting) do driver NVIDIA, necessário para Wayland.
    modesetting.enable = true;
    # powerManagement.enable já ativa nvidia-suspend/resume/hibernate e
    # NVreg_PreserveVideoMemoryAllocations=1 no módulo do kernel.
    powerManagement.enable = true;
    # Desativa o gerenciamento fino (usado em notebooks com GPU híbrida).
    powerManagement.finegrained = false;
    # Usa o módulo kernel open da NVIDIA (suportado pela GPU atual).
    open = true;
    # Instala o painel nvidia-settings.
    nvidiaSettings = true;
    # Versão do driver: pacote mais recente disponível no kernel em uso.
    package = config.boot.kernelPackages.nvidiaPackages.latest;
  };

  # Evita perda de memória de vídeo no suspend/resume (arquivo temporário
  # persistente em /var/tmp em vez de tmpfs).
  boot.kernelParams = [ "nvidia.NVreg_TemporaryFilePath=/var/tmp" ];

  # Variáveis de ambiente para aceleração de vídeo e Wayland nos navegadores
  # e aplicações gráficas.
  environment.variables = {
    # Força aplicações Electron/Chromium a usarem Wayland nativo.
    NIXOS_OZONE_WL = "1";
    # Tema padrão do GTK para aplicações que ainda usam GTK2/3.
    GTK_THEME = "adw-gtk3-dark";
    # Driver VA-API da NVIDIA para decodificação de vídeo por hardware.
    LIBVA_DRIVER_NAME = "nvidia";
    # Backend GBM do DRM da NVIDIA.
    GBM_BACKEND = "nvidia-drm";
    # Seleciona a biblioteca GLX da NVIDIA.
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    # Backend direto para descodificação de vídeo.
    NVD_BACKEND = "direct";
  };

  # Integração com containers (CUDA em Docker/Podman).
  hardware.nvidia-container-toolkit.enable = true;

  # Aceleração gráfica geral (OpenGL, Vulkan) com suporte a aplicações 32-bit.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
}
