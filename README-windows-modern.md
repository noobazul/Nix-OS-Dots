# Windows 11 KDE + busca Nixpkgs (host `dell`)

Configuração reproduzível do tema Windows 11 KDE (modo escuro), da pesquisa de
pacotes `nixpkgs` integrada **no Menu Iniciar e no KRunner** (somente consulta /
cópia — **nunca instala pacotes**), e do idioma português brasileiro.

## Aplicar

```bash
sudo nixos-rebuild switch --flake /home/efraimgds/Nix-OS-Dots-master#Dell
```

Depois, remova a instalação avulsa antiga do tema no perfil do usuário (para que
o CLI corrigido da flake não seja sombreado) e faça **logout e login** uma vez:

```bash
nix profile remove windows-11-kde-theme
rm -f ~/.local/share/krunner/dbusplugins/nixpkgs.desktop \
      ~/.local/share/dbus-1/services/org.kde.runners.nixpkgs.service
```

Isso carrega o locale `pt_BR.UTF-8`, os plugins nativos do tema e o serviço
`windows-modern-session-setup`, removendo os arquivos avulsos que sombreariam os
da flake. Outras máquinas com Plasma 6 só precisam importar
`modules/windows-modern.nix` (não há nada específico do Dell nele).

## O que a flake instala (módulo `modules/windows-modern.nix`)

| Arquivo | Finalidade |
| --- | --- |
| `flake.nix` / `flake.lock` | Entrada `windows-11-kde-theme` fixada em `v2.0.1` (`10e74f04…`), com `nixpkgs` compartilhado |
| `hosts/dell/configuration.nix` | `i18n.defaultLocale = "pt_BR.UTF-8"` e `i18n.supportedLocales` |
| `pkgs/windows-modern/patches/cli-nixos-preflight.patch` | Corrige o preflight da CLI do tema no NixOS (`kwin_wayland` com `dumpable=0`) |
| `pkgs/windows-modern/patches/startmenu-searchpage.patch` + `startmenu/*.qml` | Integra busca/cópia/detalhes de `nixpkgs` no `org.kde.windowsmodern.startmenu` |
| `pkgs/windows-modern/scripts/nixpkgs-*` | Helpers de índice local, detalhes/opções ao vivo, cópia (Klipper) e abertura de URL |
| `pkgs/windows-modern/scripts/nixpkgs-krunner` | Runner D-Bus `org.kde.krunner1` (`Match`, `Run`, `Actions`, `Config`) |
| `pkgs/windows-modern/files/nixpkgs.desktop` | Registro `Plasma/Runner` em `share/krunner/dbusplugins/` |
| `pkgs/windows-modern/files/org.kde.runners.nixpkgs.service` | Ativação D-Bus sob demanda do runner |
| `pkgs/windows-modern/scripts/pt-br-locale-build` | Compila `pt_BR.UTF-8`/`en_US.UTF-8` em `~/.local/share/locale` (sem root) |
| `systemd.user.services.windows-modern-session-setup` | Ativação idempotente no login: locale, `plasma-localerc`, link do plasmoid e tema escuro |

## Como pesquisar

- **KRunner** (`Alt+Espaço`): digite `nix:firefox`, `nix git`, `nix:python3` etc.
  - `Enter` / «Copiar comando nix-shell -p» → copia `nix-shell -p <attr>`
  - Ações do menu: `Copiar pkgs.<atributo>`, `Copiar nome do atributo`,
    `Abrir página no site do Nix`, `Copiar detalhes e opções`
- **Menu Iniciar**: o campo de pesquisa ativa automaticamente a pílula **Nixpkgs**
  ao digitar `nix:` ou `nix `; há chips para «Detalhes e opções ↗» e «Site do Nix ↗».

## Atualizar o índice local de pacotes

O índice (`~/.cache/nixpkgs-search/index.tsv`) é gerado automaticamente na primeira
consulta e pode ser atualizado manualmente:

```bash
nixpkgs-search --refresh
```

Os detalhes e opções NixOS são consultados ao vivo em `search.nixos.org`
(cache em `~/.cache/nixpkgs-search/es-index.txt`).

## Restaurar o tema original

```bash
windows-11-kde-theme restore
```
