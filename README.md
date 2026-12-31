# Flake_Nvidia — NixOS + KDE Plasma estilo Hyprland

Configuração NixOS/KDE Plasma 6 declarativa com foco em um desktop parecido com
Hyprland/DankMaterialShell: tema escuro translúcido, tiling automático, atalhos
estilo Hyprland, painéis flutuantes com efeito de vidro, cores dinâmicas a partir
do wallpaper (imagem ou vídeo) e widgets próprios.

A configuração é dividida em módulos pequenos para facilitar manutenção.

---

## Estrutura do repositório

```text
Flake_Nvidia/
├── flake.nix                    # Entrada do flake (hosts NixOS + pacotes locais)
├── flake.lock                   # Versões travadas das dependências
├── hosts/
│   ├── desktop/                 # Host principal (este PC)
│   │   ├── configuration.nix    # Agregador: importa os módulos abaixo
│   │   ├── hardware-configuration.nix # Gerado por nixos-generate-config (específico do PC)
│   │   ├── base.nix             # Bootloader, locale, rede, usuário, áudio, X11
│   │   ├── desktop.nix          # Plasma 6, SDDM temático, Flatpak, portais XDG
│   │   ├── graphics.nix         # NVIDIA, aceleração de vídeo, suspend/resume
│   │   ├── services.nix         # KDE Connect, Steam, Sunshine, Tailscale, firewall...
│   │   ├── packages.nix         # Pacotes instalados no sistema
│   │   └── storage.nix          # SSDs extras (UUIDs em /mnt/ssd-*)
│   ├── dell/                    # Outro host do flake (não é o foco do desktop)
│   └── server/                  # Host servidor do flake
├── modules/
│   ├── kde-hyprland/
│   │   ├── default.nix          # Agregador do desktop KDE
│   │   ├── packages.nix         # Pacotes do tema/tiling/dinâmico/widgets
│   │   └── home/
│   │       ├── default.nix      # Home Manager: serviço de cores + hooks de ativação
│   │       ├── plasma-defaults.nix # KRunner, KWin, lock screen, regras de janela
│   │       ├── panels.nix       # Barra superior, dock, widgets e ícones
│   │       ├── shortcuts.nix    # Atalhos Hyprland/Polonium e hotkeys
│   │       └── system-config.nix # Tema, GTK, Darkly, kwinrc/Polonium, lock wallpaper
│   ├── eac.nix                  # Kernel CachyOS + EAC/Secure Boot (específico)
│   ├── foreground-booster.nix   # dmemcg booster para VRAM em jogos
│   └── samba.nix                # Samba/WSFD/Avahi
├── pkgs/
│   ├── kde-theme-hyprland/      # Tema "Hyprland Mocha" (cores, plasma style, look-and-feel)
│   ├── kde-material-you-colors-screenshot-helper/ # Helper KWin ScreenShot2
│   ├── kde-dynamic-theme/       # Daemon Material You + hook de sincronização
│   ├── plasma-smart-video-wallpaper-reborn/ # Plugin de wallpaper em vídeo
│   ├── plasma-sysmon-tabs/      # Widget CPU/RAM/GPU compacto com popup em abas
│   ├── kwin-hyprland-shortcuts/ # Script KWin de "mover janela e seguir workspace"
└── README.md
```

O host usado no dia a dia é `nixosConfigurations.NixOS` (definido em
`hosts/desktop/configuration.nix`).

---

## Recursos do desktop

### Tema e aparência
- Tema **Hyprland Mocha** em `pkgs/kde-theme-hyprland`:
  - esquema de cores Catppuccin Mocha com canais alpha (transparência);
  - Plasma style `hyprland-mocha` derivado do Darkly com blur-behind;
  - fundos SVG próprios para painéis e popups (cantos arredondados e
    preenchimento translúcido);
  - global theme `org.efraim.hyprlandmocha.desktop`.
- Estilo de aplicativos **Darkly** configurado em
  `modules/kde-hyprland/home/system-config.nix`: cantos arredondados, blur na
  titlebar, sombras e opacidades de menus/barras.
- Blur do KWin em `strength = 15` e `noiseStrength = 1` (efeito vidro fosco).
- SDDM temático com `where-is-my-sddm-theme` (fundo Flow, blur, input
  arredondado), configurado em `hosts/desktop/desktop.nix`.
- Tela de bloqueio com wallpaper Flow, relógio e controles de mídia.

### Tiling e atalhos (Polonium)
- **Polonium** gerencia os tiles via KWin 6, com layout Binary Tree/Dwindle
  configurado em `system-config.nix`.
- Padding de 10px por desktop e por output: o plasma-manager só escreve a chave
  global, então o hook `kwinTilingPadding` (em `home/default.nix`) preenche
  `[Tiling][Desktop_N][<output-uuid>] padding=10` a partir do
  `~/.config/kwinoutputconfig.json`.
- Classes de jogos/launchers e janelas auxiliares ficam fora do tiling
  (`UntileWindowClasses` e regras de janelas flutuantes em `plasma-defaults.nix`).
- Atalhos em `home/shortcuts.nix`:
  - `Meta+Q` fechar, `Meta+F` fullscreen;
  - `Meta+Setas` foco em tiles; `Meta+Shift+Setas` mover/reposicionar;
  - `Meta+Ctrl+Setas` redimensionar tiles;
  - `Meta+V` / `Meta+Shift+Space` alternar tiling ativo;
  - `Meta+Alt+1..6` motores do Polonium; `Meta+Alt+T` toggle-all;
  - `Meta+1..5` / `Ctrl+F1..F4` trocar workspace;
  - `Meta+Shift+1..5` (ou `Meta+! @ # $ %` no layout ABNT) mover janela e
    seguir workspace via script `kwin-hyprland-shortcuts`;
  - `Meta+Ctrl+1..5` mover janela sem seguir;
  - `Meta+Return` abre Konsole; `Meta+R` abre KRunner;
  - `Meta+Alt+Shift+R` grava região no Spectacle (libera `Meta+R`).

### Painéis e widgets
Configurados em `modules/kde-hyprland/home/panels.nix`:
- **Barra superior flutuante** (`42px`, translúcida):
  Kickoff, pager de 5 workspaces, título da janela, widget de sistema,
  toolbar de música, bandeja e relógio.
- **Dock inferior flutuante** (`64px`, translúcido): ícones de apps fixos e
  tarefas agrupadas por programa.
- **Widget `org.efraim.sysmontabs`** (`pkgs/plasma-sysmon-tabs`):
  - resumo compacto na barra: **CPU / RAM / GPU**;
  - clique abre popup com abas separadas:
    - **CPU**: uso total, usuário, sistema, espera (I/O), frequência média,
      temperatura, número de núcleos, barras de uso por núcleo e os processos
      com maior uso de CPU (com PID, %CPU e memória);
    - **RAM**: usada, total, livre, cache, buffer, percentual de aplicativos,
      swap e os processos com maior uso de RAM;
    - **GPU**: uso, modelo, VRAM usada/total, temperatura, energia, frequências
      do núcleo/memória e processos usando GPU com tipo de contexto
      (`CUDA/Compute`, `Gráficos`, `CUDA + Gráficos`), VRAM e mecanismos ativos
      (`SM`, `MEM`, `ENC`, `DEC`, `JPG`, `OFA` — `ENC`/`DEC` indicam
      codificação/decodificação de vídeo).
  - Os processos são coletados a cada ~2,5s pelo helper
    `plasma-sysmon-tabs-helper` (instalado em `pkgs/plasma-sysmon-tabs`), usando
    `ps` para CPU/RAM e `nvidia-smi pmon`/`nvidia-smi --query-compute-apps` para
    a GPU.
- `plasmusic-toolbar` para controles de mídia, com ícone no mesmo tamanho dos
  demais (~22px) e barra de progresso discreta.
- Bandeja com ícones limitados a 22px e sem o `mediacontroller` duplicado.

### KRunner, Kickoff, lock screen
- KRunner centralizado, ativado ao digitar no desktop, com sugestões.
- Kickoff com favoritos fixos, popup ajustado e botões sem legenda.
- Tela de bloqueio configurada via plasma-manager com wallpaper padrão Flow.

### Cores dinâmicas (imagem e vídeo)
Fluxo:
1. `kde-material-you-colors` roda como serviço de usuário
   (`kde-material-you-colors.service`, definido em `home/default.nix`).
2. Para imagens ele lê o arquivo do wallpaper; para vídeos/plugins que não
   expõem imagem, usa o helper `kde-material-you-colors-screenshot-helper`
   (KWin `ScreenShot2`) para capturar o desktop.
3. O KMYC gera `~/.local/share/color-schemes/MaterialYouDark.colors`.
4. O hook `kde-theme-refresh` (`pkgs/kde-dynamic-theme/refresh.py`):
   - converte o esquema para `HyprlandDynamic.colors` preservando alpha
     (suporta tanto `r,g,b,a` quanto `#AARRGGBB`);
   - aplica no Plasma com `plasma-apply-colorscheme`;
   - garante Darkly, Papirus-Dark, Bibata e Plasma style `hyprland-mocha`;
   - gera CSS de GTK 3/4 em `~/.config/gtk-3.0` e `gtk-4.0`;
   - gera QuickCSS dinâmico do Vesktop (sem sobrescrever se o usuário tiver
     personalizado sem o marcador `hyprland-dynamic`).
5. O KMYC também cuida do Konsole (opacidade 75 + blur) e exporta cores pywal
   em `~/.cache/wal/colors.json`.

Parâmetros do daemon ficam em `pkgs/kde-dynamic-theme/default.nix`:
- `--screenshot-delay 6`: para vídeo, recaptura/atualiza as cores a cada ~6s.
  Aumente esse valor se quiser menos CPU/atualizações.
- `--konsole-opacity-dark 75`, `--konsole-blur`, `--pywal`, `--pywaldark`.

Logs:
```bash
systemctl --user status kde-material-you-colors
journalctl --user -u kde-material-you-colors -f
tail -f ~/.local/share/kde-material-you-colors/kde-material-you-colors.log
```

### Wallpaper em imagem ou vídeo
- O plugin **Smart Video Wallpaper Reborn** v2.18.0 é instalado pelo módulo e
  aparece em **Configurar Área de Trabalho → Papel de Parede** como
  `Smart Video Wallpaper Reborn`.
- Escolha qualquer imagem ou vídeo pela interface do Plasma.
- **O wallpaper NÃO é gerenciado pelo plasma-manager**: a escolha do usuário
  fica em `~/.config/plasma-org.kde.plasma.desktop-appletsrc` e é preservada
  após reiniciar/rebuildar. O antigo script que forçava Flow é removido na
  ativação (`cleanupLegacyPlasmaWallpaper` em `home/default.nix`).
- O wallpaper padrão do SDDM e da tela de bloqueio continua sendo o Flow.

### GTK / Flatpak / portais
- GTK 3/4 configurados com `adw-gtk3-dark`, Papirus-Dark (pastas Catppuccin
  Mocha/Mauve) e cursor Bibata.
- `xdg-desktop-portal` prioriza KDE com fallback para GTK; Settings/Secret/
  Notification apontam para KDE/kwallet/plasmanotify.
- Flatpak habilitado; apps Flatpak não são declarados no flake.

### NVIDIA
Em `hosts/desktop/graphics.nix`:
- driver `nvidia` com `modesetting`, `powerManagement.enable` (ativa
  `nvidia-suspend/resume/hibernate` e preservação de VRAM), driver `open`;
- `NVreg_TemporaryFilePath=/var/tmp` para suspend/resume;
- variáveis de aceleração Wayland/VA-API/GLX;
- NVIDIA Container Toolkit e `hardware.graphics` 32-bit.

### GPU Screen Recorder
`hosts/desktop/services.nix` habilita `programs.gpu-screen-recorder.ui.enable`.
Isso instala o `gsr-ui` + `gpu-screen-recorder` já com os wrappers de
capabilities em `/run/wrappers/bin`:
- `gsr-global-hotkeys` (`cap_setuid+ep`): necessário para os atalhos globais
  (`Alt+Z`, gravação, replay, screenshot etc.) lerem `/dev/input`;
- `gsr-kms-server` (`cap_sys_admin+ep`): captura KMS.

Sem esse módulo (`programs.gpu-screen-recorder`) e usando só o pacote em
`environment.systemPackages`, o `gsr-ui` abre mas os atalhos globais não
funcionam no Wayland.

### KDE Connect — Monitor Virtual (KRDP + KRDC)
O plugin `virtualmonitor` do KDE Connect inicia `krdpserver --virtual-monitor`
na máquina local (porta 5901+) e manda um pedido para a outra máquina abrir o
`krdc` em `rdp://...`. Para funcionar nos dois sentidos:
- `krdp` (krdpserver) e `krdc` instalados nas duas máquinas (o Plasma 6 já
  inclui `krdp`);
- portas TCP **5900–5920** abertas no firewall (além das 1714–1764 do KDE
  Connect);
- certificado TLS válido em `~/.local/share/krdpserver/krdp.crt` + chave, e
  caminhos configurados em `~/.config/krdpserverrc` (`[General] Certificate` e
  `CertificateKey`). Sem isso o krdpserver sai com
  `A valid TLS certificate and key is required for the server to run!`.

O módulo `modules/krdp-certificates.nix` (usado pelos hosts desktop e Dell)
gera o certificado/chave por usuário na ativação e abre as portas 5900–5920.
Se algum dos dois lados não tiver feito rebuild depois dessa mudança, o
Monitor Virtual falha.

### SSDs extras
`hosts/desktop/storage.nix` monta `/mnt/ssd-btrfs` e `/mnt/ssd-ext4` com
`nofail`, `x-systemd.automount`, `x-systemd.device-timeout=5` e `x-gvfs-show`
(aparecem no Dolphin e não bloqueiam o boot se ausentes).

Os sistemas de arquivos **Btrfs** usam `compress=zstd`: `/`, `/home` e `/nix`
em `hosts/desktop/hardware-configuration.nix`, além de `/mnt/ssd-btrfs` em
`hosts/desktop/storage.nix`. O Dell já tinha `compress=zstd` no
`hosts/dell/disk-config.nix`. A compressão vale para novas gravações; dados
antigos podem ser recomprimidos manualmente com
`sudo btrfs filesystem defragment -r -czstd /caminho`.

### Módulos específicos/opcionais
- `modules/eac.nix`: kernel CachyOS EAC, Secure Boot/lockdown, serviço EAC.
- `modules/foreground-booster.nix`: `dmemcg-booster` para prioridade de VRAM.
- `modules/samba.nix`: Samba + wsdd + Avahi.

---

## Manutenção: onde mexer em cada coisa

| Quero mudar... | Arquivo |
|---|---|
| Aplicar/testar sistema | `hosts/desktop/configuration.nix` e módulos importados |
| Bootloader, locale, rede, usuário, áudio | `hosts/desktop/base.nix` |
| Plasma/SDDM temático, Flatpak, portais | `hosts/desktop/desktop.nix` |
| NVIDIA, variáveis de vídeo, suspend | `hosts/desktop/graphics.nix` |
| Steam, Sunshine, Tailscale, firewall, KDE Connect | `hosts/desktop/services.nix` |
| Apps do sistema | `hosts/desktop/packages.nix` |
| SSDs extras/UUIDs | `hosts/desktop/storage.nix` |
| Pacotes do tema/dinâmico/widgets KDE | `modules/kde-hyprland/packages.nix` |
| Serviço de cores, hooks de ativação | `modules/kde-hyprland/home/default.nix` |
| KRunner, KWin, tela de bloqueio, regras | `modules/kde-hyprland/home/plasma-defaults.nix` |
| Barra superior, dock e widgets | `modules/kde-hyprland/home/panels.nix` |
| Atalhos e hotkeys | `modules/kde-hyprland/home/shortcuts.nix` |
| Cores estáticas, GTK, Darkly, Polonium | `modules/kde-hyprland/home/system-config.nix` |
| Tema Hyprland Mocha (cores/SVG) | `pkgs/kde-theme-hyprland/` |
| Daemon de cores/delay do vídeo | `pkgs/kde-dynamic-theme/default.nix` |
| Hook de cores (GTK/Vesktop/alpha) | `pkgs/kde-dynamic-theme/refresh.py` |
| Widget de CPU/RAM/GPU | `pkgs/plasma-sysmon-tabs/contents/ui/` |
| Atalhos de mover workspace | `pkgs/kwin-hyprland-shortcuts/` |
| Tema do SDDM | `hosts/desktop/desktop.nix` |

### Comandos úteis
```bash
# Validar avaliação sem aplicar
nix eval .#nixosConfigurations.NixOS.config.system.build.toplevel.drvPath

# Build completo sem aplicar
nix build --no-link --print-out-paths \
  .#nixosConfigurations.NixOS.config.system.build.toplevel

# Aplicar no sistema atual
sudo nixos-rebuild switch --flake .#NixOS

# Atualizar dependências do flake (nixpkgs, home-manager, plasma-manager...)
nix flake update

# Ver os pacotes customizados expostos pelo flake
nix flake show
```

> Importante: o flake avalia arquivos versionados no git. Depois de criar ou
> editar arquivos novos, rode `git add -A` antes de `nixos-rebuild`/`nix build`.

### Observações de runtime do Plasma/plasma-manager
- Alterações em `home/panels.nix` fazem o plasma-manager recriar os painéis no
  próximo login (script `desktop_script_panels`).
- Configurações de `programs.plasma.configFile` são escritas na ativação do
  Home Manager (`configure-plasma`).
- O hook `kwinTilingPadding` roda na ativação e grava o padding por output; se
  mudar de monitor, rode novamente um rebuild/login para atualizar os UUIDs.
- O perfil do Konsole e o esquema de cores dinâmico são gerados em runtime pelo
  KMYC; o primeiro login após o switch aplica o tema.
- **Não grave `AccentColor` no `kdeglobals`**: no Plasma 6.8 isso faz o
  `plasma-apply-colorscheme` recalcular `[Colors:Selection]` com alpha 0/1,
  deixando os nomes de arquivos selecionados invisíveis no Dolphin. O hook
  `kde-theme-refresh` e o `system-config.nix` removem essa chave; a cor de
  destaque vem do próprio esquema `HyprlandDynamic`.

---

## Instalar em outro PC (NixOS + NVIDIA)

O flake foi feito para o host `NixOS`; para replicar em outra máquina:

1. Copie o diretório inteiro `Flake_Nvidia` (não só o `flake.nix`).
2. Gere o hardware config da máquina nova:
   ```bash
   nixos-generate-config --show-hardware-config > hosts/desktop/hardware-configuration.nix
   ```
3. Ajuste:
   - `hosts/desktop/storage.nix`: troque/remova os UUIDs dos SSDs extras.
   - `hosts/desktop/configuration.nix`: remova `(mods + "/eac.nix")` se não
     quiser o kernel CachyOS com Secure Boot/lockdown/EAC (provavelmente
     necessário em outro PC); opcionalmente remova
     `(mods + "/foreground-booster.nix")` se não usar esse kernel.
   - `hosts/desktop/base.nix`: se a CPU for Intel, troque
     `hardware.cpu.amd.updateMicrocode` por
     `hardware.cpu.intel.updateMicrocode`.
   - `hosts/desktop/graphics.nix`: se a GPU NVIDIA for antiga e não suportar o
     driver open, use `open = false`.
   - Usuário: o padrão é `efraim` (UID 1001). Se usar outro nome, ajuste
     `users.users.<nome>` em `base.nix` e `home-manager.users.<nome>` em
     `modules/kde-hyprland/default.nix` (e `modules/eac.nix`, se mantiver).
4. Aplique:
   ```bash
   sudo nixos-rebuild switch --flake .#NixOS
   ```
   ou, em instalação limpa:
   ```bash
   sudo nixos-install --flake .#NixOS
   ```
5. Defina a senha do usuário (`passwd`) e faça login.
6. Escolha o wallpaper (imagem ou vídeo) manualmente em Configurar Área de
   Trabalho → Papel de Parede; a partir daí ele é preservado.

Não fazem parte do flake: senhas/segredos, chaves Secure Boot (`sbctl`), apps
Flatpak instalados, jogos/Steam, perfis de navegador e wallpapers pessoais
como os de `/mnt/ssd-ext4/Wallpapers Animados`.
