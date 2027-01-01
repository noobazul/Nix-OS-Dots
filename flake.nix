{
  description = "Teste Duvidoso";

  # Dependências externas do flake (cada uma tem versão travada no flake.lock).
  inputs = {
    # Nixpkgs unstable: base de pacotes e módulos NixOS usada por todos os hosts.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Disko: particionamento declarativo de discos (usado nos hosts Dell e Server).
    disko = {
      url = "git+https://github.com/nix-community/disko?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Kernel CachyOS com otimizações (usado pelo módulo eac.nix).
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel";
    # Serviço Easy Anti-Cheat (arquivo baixado da Epic, sem flake.nix).
    eac-service = {
      url = "https://modules-cdn.eac-prod.on.epicgames.com/service/linux_x64/easyanticheat_eos_setup";
      flake = false;
    };
    # Home Manager: configuração declarativa do usuário (Plasma, GTK, serviços).
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Plasma-manager: módulo do Home Manager para configurar o KDE Plasma.
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    # Tema visual do Windows 11 usado no host Dell.
    windows-11-kde-theme = {
      url = "github:YohakuSama/Windows-11-KDE-Theme/v2.0.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Overlay nixTXgs (pacotes adicionais do host desktop).
    nixTXgs = {
      url = "github:TXG0Fk3/nixTXgs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # sops-nix: descriptografa segredos cifrados no /run/secrets na ativação.
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Saídas do flake: configurações NixOS, módulos reutilizáveis e pacotes locais.
  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nixTXgs,
      ...
    }@inputs:
    let
      # Atalhos para as pastas modules/ e hosts/ do repositório.
      mods = ./modules;
      hosts = ./hosts;
    in
    {
      # Host principal: desktop com KDE Plasma estilo Hyprland.
      nixosConfigurations.NixOS = nixpkgs.lib.nixosSystem {
        # Passa inputs, mods e hosts para todos os módulos do host.
        specialArgs = { inherit inputs mods hosts; };
        system = "x86_64-linux";
        modules = [
          # Samba/compartilhamento de arquivos.
          (mods + "/samba.nix")
          # Agregador do host desktop (importa base/desktop/graphics/etc.).
          (hosts + "/desktop/configuration.nix")
          # Overlay de pacotes do nixTXgs aplicado ao nixpkgs do host.
          { nixpkgs.overlays = [ nixTXgs.overlays.default ]; }
        ];
      };

      # Notebook Dell: configuração própria com disko e tema Windows moderno.
      nixosConfigurations.Dell = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs mods hosts; };
        system = "x86_64-linux";
        modules = [
          # Módulo NixOS do Disko para aplicar disk-config.nix.
          inputs.disko.nixosModules.disko
          (mods + "/samba.nix")
          #RDP
          (mods + "/krdp-certificates.nix")
          # Particionamento/formatação declarados para o Dell.
          (hosts + "/dell/disk-config.nix")
          # Configuração principal do Dell (hardware, Plasma, pacotes).
          (hosts + "/dell/configuration.nix")
          # Ajustes visuais estilo Windows 11 no KDE.
          (mods + "/windows-modern.nix")
          # Busca de pacotes Nixpkgs pelo KRunner.
          (mods + "/nixpkgs-search.nix")
          # Tradução pt-BR para ferramentas do sistema.
          (mods + "/pt-br-locale.nix")
          # Overlay de pacotes do nixTXgs aplicado ao nixpkgs do host.
          { nixpkgs.overlays = [ nixTXgs.overlays.default ]; }
        ];
      };

      # Servidor: host de serviços de mídia/download com Disko.
      nixosConfigurations.Server = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs mods hosts; };
        system = "x86_64-linux";
        modules = [
          inputs.disko.nixosModules.disko
          # Módulo que lê secrets/server.yaml e grava em /run/secrets.
          inputs.sops-nix.nixosModules.sops
          (mods + "/samba.nix")
          (hosts + "/server/disk-config.nix")
          (hosts + "/server/configuration.nix")
          # Segredos e túnel Cloudflare do Server.
          (hosts + "/server/secrets.nix")
          (hosts + "/server/cloudflared.nix")
        ];
      };

      # Módulos NixOS reutilizáveis exportados pelo flake.
      nixosModules = {
        nixpkgs-search = ./modules/nixpkgs-search.nix;
        windows-modern = ./modules/windows-modern.nix;
        pt-br-locale = ./modules/pt-br-locale.nix;
      };

      # Pacotes locais construídos pelo flake para x86_64-linux.
      packages.x86_64-linux =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          # Helper de screenshot compartilhado entre o pacote e o daemon de tema.
          screenshotHelper = pkgs.callPackage ./pkgs/kde-material-you-colors-screenshot-helper { };
        in
        {
          # Tema Hyprland Mocha (cores com alpha, plasma style, global theme).
          kde-theme-hyprland = pkgs.callPackage ./pkgs/kde-theme-hyprland { };
          # Script KWin de atalhos movetoworkspace do Hyprland.
          kwin-hyprland-shortcuts = pkgs.callPackage ./pkgs/kwin-hyprland-shortcuts { };
          # Binário que captura o desktop via KWin ScreenShot2.
          kde-material-you-colors-screenshot-helper = screenshotHelper;
          # Serviço/hook de cores dinâmicas Material You a partir do wallpaper.
          kde-dynamic-theme = pkgs.callPackage ./pkgs/kde-dynamic-theme {
            kde-material-you-colors-screenshot-helper = screenshotHelper;
          };
          # Plugin Smart Video Wallpaper Reborn para wallpapers de vídeo.
          plasma-smart-video-wallpaper-reborn =
            pkgs.callPackage ./pkgs/plasma-smart-video-wallpaper-reborn
              { };
          # Widget de monitor do sistema com abas CPU/RAM/GPU.
          plasma-sysmon-tabs = pkgs.callPackage ./pkgs/plasma-sysmon-tabs { };
          # Ferramentas de busca de pacotes Nixpkgs (scripts e helper).
          nixpkgs-search-tools = (pkgs.callPackage ./pkgs/nixpkgs-search { }).nixpkgsTools;
          # Script do KRunner que consulta o nixpkgs-search.
          nixpkgs-krunner = (pkgs.callPackage ./pkgs/nixpkgs-search { }).krunnerScript;
        };
    };
}
