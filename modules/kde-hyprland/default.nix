{
  inputs,
  ...
}:

# Módulo agregador do desktop KDE estilo Hyprland.
# - packages.nix instala tema, widgets, scriplets e utilitários no sistema.
# - home-manager + plasma-manager aplicam a configuração do usuário efraim
#   (padrões do Plasma, painéis, atalhos e aparência) de forma declarativa.
# Os pacotes ficam em packages.nix e a configuração do usuário (Home Manager +
# plasma-manager) é dividida em módulos menores em ./home/.
{
  # Importa o módulo que instala os pacotes do desktop no sistema.
  imports = [
    ./packages.nix
  ];

  home-manager = {
    # Usa os mesmos pacotes/versões do nixpkgs do sistema (evita duplicação).
    useGlobalPkgs = true;
    # Instala pacotes do Home Manager em ~/.nix-profile via user packages.
    useUserPackages = true;
    # Renomeia arquivos existentes para .hm-backup em vez de falhar/sobrescrever.
    backupFileExtension = "hm-backup";

    # Configuração do usuário principal do desktop.
    users.efraim = {
      # Módulos importados: integração plasma-manager + ajustes do usuário.
      imports = [
        inputs.plasma-manager.homeModules.plasma-manager
        # Serviço de cores dinâmicas e hooks de ativação.
        ./home/default.nix
        # Padrões do Plasma: KRunner, KWin, efeitos, regras de janela.
        ./home/plasma-defaults.nix
        # Barra superior, dock e widgets.
        ./home/panels.nix
        # Atalhos de teclado estilo Hyprland/Polonium.
        ./home/shortcuts.nix
        # Tema, GTK, Darkly, Polonium e tela de bloqueio.
        ./home/system-config.nix
      ];
    };
  };
}
