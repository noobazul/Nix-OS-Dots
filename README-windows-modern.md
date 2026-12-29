# Windows 11 KDE + busca Nixpkgs (host `dell`)

Configuração reproduzível em três partes independentes:

1. **Busca Nixpkgs** (`modules/nixpkgs-search.nix` + `pkgs/nixpkgs-search/`) —
   pesquisa de pacotes no **KRunner** e por linha de comando, somente
   consulta/cópia (`nix-shell -p <attr>`, `pkgs.<attr>`, nome, detalhes/opções,
   site do Nix). **Nunca instala pacotes.** Não depende de tema, locale ou
   hardware: funciona em qualquer NixOS com Plasma 6 (KF6).
2. **Tema Windows 11 KDE** (`modules/windows-modern.nix` +
   `pkgs/windows-modern/`) — tema escuro v2.0.1, CLI corrigida para o NixOS e
   patch do menu Iniciar (`org.kde.windowsmodern.startmenu`) com a busca Nixpkgs
   integrada. Importa o módulo de busca porque o patch do menu Iniciar usa os
   helpers.
3. **Idioma pt_BR** (`modules/pt-br-locale.nix` + `pkgs/pt-br-locale/`) —
   `pt_BR.UTF-8` system-wide, `LANGUAGE=pt_BR:pt` e fallback de sessão.

## Aplicar no host `dell`

```bash
sudo nixos-rebuild switch --flake /home/efraimgds/Nix-OS-Dots-master#Dell
```

Depois, remova instalações avulsas antigas e faça **logout e login** uma vez:

```bash
nix profile remove windows-11-kde-theme
rm -f ~/.local/share/krunner/dbusplugins/nixpkgs.desktop \
      ~/.local/share/dbus-1/services/org.kde.runners.nixpkgs.service
```

Isso carrega o locale `pt_BR.UTF-8`, os plugins nativos do tema e os serviços
`windows-modern-session-setup` e `pt-br-locale-session-setup`.

## Usar só a busca Nixpkgs em outro PC

Em outro flake NixOS (o host precisa apenas de `nixpkgs` + Plasma 6):

```nix
{
  inputs.nixos-dots.url = "path:/home/efraimgds/Nix-OS-Dots-master"; # ou git
  # ...
  # no nixosSystem:
  modules = [
    inputs.nixos-dots.nixosModules.nixpkgs-search
  ];
  # em qualquer módulo do host:
  services.nixpkgs-search.enable = true;
}
```

Ou copie os arquivos `modules/nixpkgs-search.nix` e `pkgs/nixpkgs-search/`
mantendo a mesma estrutura de pastas e importe `./modules/nixpkgs-search.nix`
com `services.nixpkgs-search.enable = true;`.

Também disponível sem NixOS em `packages.x86_64-linux`:

```bash
nix build /home/efraimgds/Nix-OS-Dots-master#nixpkgs-search-tools
nix build /home/efraimgds/Nix-OS-Dots-master#nixpkgs-krunner
```

Ao migrar de uma instalação avulsa, apague os arquivos locais antigos
(`~/.local/share/krunner/dbusplugins/nixpkgs.desktop` e
`~/.local/share/dbus-1/services/org.kde.runners.nixpkgs.service`) e faça
logout/login para o KRunner recarregar o plugin do sistema.

## O que cada módulo instala

| Arquivo | Finalidade |
| --- | --- |
| `flake.nix` / `flake.lock` | Entrada `windows-11-kde-theme` fixada em `v2.0.1` (`10e74f04…`), com `nixpkgs` compartilhado; expõe `nixosModules.nixpkgs-search`, `nixosModules.windows-modern` e `nixosModules.pt-br-locale` |
| `modules/nixpkgs-search.nix` | Opção `services.nixpkgs-search.enable`; instala helpers, runner, `.desktop` e serviço D-Bus |
| `modules/windows-modern.nix` | Tema escuro + plasmoid patcheado + serviço de sessão; importa `nixpkgs-search` |
| `modules/pt-br-locale.nix` | Opção `services.pt-br-locale.enable`; `i18n.defaultLocale`, `supportedLocales`, `LANGUAGE` e serviço de sessão |
| `hosts/dell/configuration.nix` | Habilita os módulos locais e define `console.keyMap = "br-abnt2"` |
| `pkgs/nixpkgs-search/scripts/nixpkgs-search` | Índice TSV local (`~/.cache/nixpkgs-search/index.tsv`), `--refresh` manual |
| `pkgs/nixpkgs-search/scripts/nixpkgs-details` | Detalhes/opções NixOS ao vivo de `search.nixos.org` (cache `es-index.txt`) |
| `pkgs/nixpkgs-search/scripts/nixpkgs-open`, `nixpkgs-copy` | Abre URL no site do Nix / copia via Klipper |
| `pkgs/nixpkgs-search/scripts/nixpkgs-krunner` | Runner D-Bus `org.kde.krunner1` (`Config`, `Match`, `Run`, `Actions`) |
| `pkgs/nixpkgs-search/files/*` | Registro `Plasma/Runner` e ativação D-Bus sob demanda |
| `pkgs/windows-modern/patches/*` + `startmenu/*.qml` | Preflight NixOS da CLI do tema e integração Nixpkgs no menu Iniciar |
| `pkgs/pt-br-locale/scripts/pt-br-locale-build` | Compila `pt_BR.UTF-8`/`en_US.UTF-8` em `~/.local/share/locale` (sem root, fallback) |

## Como pesquisar

- **KRunner** (`Alt+Espaço`): digite `nix:firefox`, `nix git`, `nix:python3` etc.
  - `Enter` / «Copiar comando nix-shell -p» → copia `nix-shell -p <attr>`
  - Ações do menu: `Copiar pkgs.<atributo>`, `Copiar nome do atributo`,
    `Abrir página no site do Nix`, `Copiar detalhes e opções`
- **Menu Iniciar** (com o tema Windows 11): o campo de pesquisa ativa
  automaticamente a pílula **Nixpkgs** ao digitar `nix:` ou `nix `; há chips
  para «Detalhes e opções ↗» e «Site do Nix ↗».
- **Terminal**: `nixpkgs-search <termo>` lista até 8 pacotes; os demais helpers
  (`nixpkgs-copy`, `nixpkgs-open`, `nixpkgs-details`) podem ser usados direto.

## Atualizar o índice local de pacotes

O índice é gerado automaticamente na primeira consulta e pode ser atualizado
manualmente:

```bash
nixpkgs-search --refresh
```

## Restaurar o tema original

```bash
windows-11-kde-theme restore
```
