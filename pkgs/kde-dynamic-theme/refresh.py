#!/usr/bin/env python3
"""Hook executado pelo kde-material-you-colors depois de gerar o esquema.

Responsabilidades:
- transformar o MaterialYouDark.colors em HyprlandDynamic.colors, preservando
  as cores do wallpaper mas aplicando os canais alpha do tema de vidro;
- aplicar esse esquema no Plasma;
- sincronizar accent/widgetStyle/ícones/tema do Plasma;
- gerar o QuickCSS do Vesktop a partir do esquema atual.
"""

# Permite anotações de tipo modernas (list[str], dict[...]).
from __future__ import annotations

# Bibliotecas padrão usadas para JSON, caminhos, regex, subprocessos e tempo.
import json
import os
import re
import shutil
import subprocess
import time
from pathlib import Path

# Caminhos base do usuário e do esquema de cores gerado pelo KMYC.
HOME = Path.home()
CONFIG = HOME / ".config"
SCHEMES = HOME / ".local/share/color-schemes"


def run(cmd: list[str]) -> None:
    """Executa um comando externo silenciosamente, ignorando falhas.

    Usado para chamadas de ferramentas do KDE (kwriteconfig6,
    plasma-apply-colorscheme, plasma-changeicons) em que uma falha não deve
    interromper o hook.
    """
    try:
        # stdout/stderr descartados para não poluir o log do daemon.
        subprocess.run(cmd, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except FileNotFoundError:
        # Se o binário não existir no PATH, simplesmente ignora.
        pass


def kwrite(file: Path, group: str, key: str, value: str, notify: bool = False) -> None:
    """Escreve uma chave em um arquivo de configuração do KDE via kwriteconfig6."""
    # Monta a chamada básica: arquivo, grupo e chave.
    cmd = ["kwriteconfig6", "--file", str(file), "--group", group, "--key", key]
    # --notify avisa os aplicativos do KDE que a configuração mudou.
    if notify:
        cmd.append("--notify")
    # Adiciona o valor como último argumento e executa.
    cmd.append(str(value))
    run(cmd)


def delete_key(file: Path, group: str, key: str) -> None:
    """Remove uma chave de um arquivo de configuração do KDE."""
    run(["kwriteconfig6", "--file", str(file), "--group", group, "--key", key, "--delete"])


def parse_colors_file(path: Path) -> dict[str, dict[str, str]]:
    """Lê um arquivo .colors do KDE e devolve dict[seção][chave] = valor."""
    sections: dict[str, dict[str, str]] = {}
    section: str | None = None
    # Itera linha a linha, ignorando linhas vazias e comentários com '#'.
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        # Cabeçalho de seção: [Colors:Window] ou [Colors:Header][Inactive].
        if line.startswith("[") and line.endswith("]"):
            section = line[1:-1]
            sections.setdefault(section, {})
        # Par chave=valor dentro da seção atual.
        elif "=" in line and section is not None:
            key, value = line.split("=", 1)
            sections[section][key.strip()] = value.strip()
    return sections


def norm_color(value: str | None, fallback: str = "#1e1e2e") -> str:
    """Normaliza uma cor para #rrggbb (formato CSS/GTK).

    Aceita '#rrggbb', '#aarrggbb' (alpha primeiro, formato do KDE Plasma 6.8)
    e 'r,g,b[,a]'. Retorna fallback se o valor for inválido.
    """
    if not value:
        return fallback
    raw = value.strip()
    # Cores em hexadecimal.
    if raw.startswith("#"):
        if len(raw) == 7:
            return raw.lower()
        if len(raw) == 9:
            # QColor/KDE usam #AARRGGBB; CSS/GTK espera #RRGGBB.
            return "#" + raw[3:].lower()
        return fallback
    # Cores no formato "r,g,b" ou "r,g,b,a".
    parts = [p.strip() for p in raw.split(",")]
    if len(parts) < 3:
        return fallback
    try:
        # Converte para int e limita cada canal ao intervalo 0-255.
        r, g, b = (int(parts[i]) for i in range(3))
        return f"#{max(0, min(255, r)):02x}{max(0, min(255, g)):02x}{max(0, min(255, b)):02x}"
    except ValueError:
        return fallback


def load_wal_colors() -> dict[str, str]:
    """Lê a paleta exportada pelo pywal16 (~/.cache/wal/colors.json)."""
    path = HOME / ".cache/wal/colors.json"
    # Se o arquivo não existir ou estiver inválido, retorna paleta vazia.
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}
    # Junta as cores especiais (background/foreground) com as cores numeradas.
    merged = {}
    merged.update(data.get("special") or {})
    merged.update(data.get("colors") or {})
    # Normaliza cada valor e descarta entradas que não sejam strings.
    return {
        key: norm_color(value, "")
        for key, value in merged.items()
        if isinstance(value, str)
    }


def rgb_tuple(value: str | None, fallback: tuple[int, int, int] = (30, 30, 46)) -> tuple[int, int, int]:
    """Converte uma cor em tupla (r, g, b), aceitando hex ou 'r,g,b'."""
    if not value:
        return fallback
    raw = value.strip()
    if raw.startswith("#"):
        digits = raw[1:]
        if len(digits) == 8:
            # #AARRGGBB (formato usado pelo KDE Plasma 6.8)
            digits = digits[2:]
        if len(digits) == 6:
            try:
                return (
                    int(digits[0:2], 16),
                    int(digits[2:4], 16),
                    int(digits[4:6], 16),
                )
            except ValueError:
                return fallback
        return fallback
    try:
        # Formato "r,g,b" ou "r,g,b,a" (ignora o alpha).
        parts = [p.strip() for p in raw.split(",")]
        return (int(parts[0]), int(parts[1]), int(parts[2]))
    except (ValueError, IndexError):
        return fallback


def with_alpha(value: str, alpha: int) -> str | None:
    """Aplica alpha preservando o formato (RGB vírgula ou #AARRGGBB)."""
    # Formato "r,g,b" ou "r,g,b,a": substitui/adiciona o alpha no final.
    if re.fullmatch(r"\d+,\d+,\d+(?:,\d+)?", value):
        rgb = ",".join(value.split(",")[:3])
        return f"{rgb},{alpha}"
    # #RRGGBB vira #AARRGGBB (alpha primeiro, como o KDE espera).
    if re.fullmatch(r"#[0-9a-fA-F]{6}", value):
        return f"#{alpha:02x}{value[1:].lower()}"
    # Já está em #AARRGGBB: troca apenas o par de alpha.
    if re.fullmatch(r"#[0-9a-fA-F]{8}", value):
        # O primeiro par é alpha (#AARRGGBB).
        return f"#{alpha:02x}{value[3:].lower()}"
    return None


# Mapa de opacidade (0-255) aplicado aos fundos das seções do esquema.
# Valores < 255 deixam as superfícies translúcidas (com blur do KWin por trás).
ALPHAS = {
    ("Colors:Window", "BackgroundNormal"): 190,
    ("Colors:Window", "BackgroundAlternate"): 180,
    ("Colors:View", "BackgroundNormal"): 185,
    ("Colors:View", "BackgroundAlternate"): 170,
    ("Colors:Button", "BackgroundNormal"): 220,
    ("Colors:Button", "BackgroundAlternate"): 210,
    ("Colors:Complementary", "BackgroundNormal"): 215,
    ("Colors:Complementary", "BackgroundAlternate"): 205,
    ("Colors:Header", "BackgroundNormal"): 195,
    ("Colors:Header", "BackgroundAlternate"): 190,
    ("Colors:Tooltip", "BackgroundNormal"): 230,
    ("Colors:Tooltip", "BackgroundAlternate"): 220,
}


def patch_scheme() -> Path | None:
    """Cria HyprlandDynamic.colors a partir do MaterialYouDark.colors.

    Copia todas as cores geradas pelo Material You e injeta os canais alpha
    do tema de vidro, além de renomear o esquema para HyprlandDynamic.
    """
    # O esquema precisa ter sido gerado pelo kde-material-you-colors.
    src = SCHEMES / "MaterialYouDark.colors"
    if not src.exists():
        return None

    # Arquivo de destino e buffer de linhas processadas.
    dst = SCHEMES / "HyprlandDynamic.colors"
    out: list[str] = []
    section = ""

    # Percorre cada linha do esquema original.
    for raw in src.read_text(encoding="utf-8").splitlines():
        stripped = raw.strip()
        # Mantém cabeçalhos de seção exatamente como estão.
        if stripped.startswith("[") and stripped.endswith("]"):
            section = stripped[1:-1]
            out.append(raw)
            continue

        # Processa pares chave=valor.
        if "=" in raw:
            key_part, value_part = raw.split("=", 1)
            key = key_part.strip()
            value = value_part.strip()
            # Seção base sem o sufixo [Inactive] (ex.: "Colors:Header" de
            # "Colors:Header][Inactive").
            base_section = section.split("][")[0]
            alpha: int | None = None

            # Define a opacidade conforme a seção/chave.
            if base_section == "Colors:Header":
                # Headers inativos ficam um pouco mais transparentes.
                alpha = 180 if "Inactive" in section else ALPHAS.get((base_section, key))
            elif base_section == "WM" and key in ("activeBackground", "inactiveBackground"):
                # Fundo da barra de título das janelas (ativa/inativa).
                alpha = 195 if key == "activeBackground" else 180
            else:
                alpha = ALPHAS.get((base_section, key))

            # Aplica alpha quando a chave está no mapa.
            patched = with_alpha(value, alpha) if alpha is not None else None
            if patched is not None:
                raw = f"{key_part}={patched}"
            # Renomeia o esquema no grupo [General].
            elif base_section == "General" and key == "ColorScheme":
                raw = "ColorScheme=HyprlandDynamic"
            elif base_section == "General" and key == "Name":
                raw = "Name=Hyprland Dynamic"

        out.append(raw)

    # Garante a pasta destino e grava o arquivo final.
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_text("\n".join(out) + "\n", encoding="utf-8")
    return dst


def apply_dynamic_scheme() -> None:
    """Ponto principal do hook: aplica o esquema e sincroniza apps."""
    # Gera HyprlandDynamic.colors a partir do esquema Material You.
    dst = patch_scheme()
    if dst is None:
        return

    # Bug do KColorScheme/Plasma 6.8: se AccentColor existir no kdeglobals,
    # plasma-apply-colorscheme recalcula a seleção com alpha 0/1 (o texto
    # selecionado no Dolphin fica invisível). A cor de destaque vem do próprio
    # esquema; então removemos a chave antes de aplicar.
    delete_key(CONFIG / "kdeglobals", "General", "AccentColor")
    # Aplica o novo esquema de cores em todos os componentes do Plasma.
    run(["plasma-apply-colorscheme", "HyprlandDynamic"])
    # Dá tempo para o kde-gtk-config sincronizar colors.css/gtk.css antes de
    # adicionarmos nossos imports dinâmicos.
    time.sleep(0.5)

    # Relê o esquema final para extrair as cores usadas nos CSS.
    data = parse_colors_file(dst)
    window = data.get("Colors:Window", {})
    selection = data.get("Colors:Selection", {})
    view = data.get("Colors:View", {})
    header = data.get("Colors:Header", {})

    # Cores derivadas: destaque, primeiro plano, fundos e texto.
    primary = window.get("DecorationFocus") or selection.get("BackgroundNormal")
    on_primary = selection.get("ForegroundNormal") or window.get("ForegroundNormal")
    bg = window.get("BackgroundNormal")
    surface = view.get("BackgroundNormal") or window.get("BackgroundNormal")
    surface_alt = header.get("BackgroundNormal") or surface
    fg = window.get("ForegroundNormal")
    muted = window.get("ForegroundInactive")

    # Garante os componentes do tema Hyprland Mocha mesmo depois do Material You.
    # - Darkly como estilo de widgets;
    # - Papirus-Dark como tema de ícones;
    # - hyprland-mocha como Plasma style;
    # - Bibata-Modern-Ice como cursor.
    kwrite(CONFIG / "kdeglobals", "KDE", "widgetStyle", "Darkly", notify=True)
    kwrite(CONFIG / "kdeglobals", "Icons", "Theme", "Papirus-Dark", notify=True)
    kwrite(CONFIG / "plasmarc", "Theme", "name", "hyprland-mocha", notify=True)
    kwrite(CONFIG / "kcminputrc", "Mouse", "cursorTheme", "Bibata-Modern-Ice")
    # Recarrega os ícones nos aplicativos abertos.
    run(["plasma-changeicons", "Papirus-Dark"])

    # Gera/atualiza CSS do GTK e QuickCSS do Vesktop com as novas cores.
    write_gtk_css(primary, on_primary, bg, surface, surface_alt, fg, muted)
    write_vesktop_css(primary, on_primary, bg, surface, surface_alt, fg, muted)


def write_gtk_css(
    primary: str | None,
    on_primary: str | None,
    bg: str | None,
    surface: str | None,
    surface_alt: str | None,
    fg: str | None,
    muted: str | None,
) -> None:
    """Gera CSS do GTK 3/4 a partir da paleta do pywal + esquema Material You."""
    # Carrega a paleta do pywal (pode estar vazia; as cores do Plasma servem de fallback).
    wal = load_wal_colors()

    # Mistura as cores do pywal (preferência) com as do esquema Material You.
    accent = norm_color(primary or wal.get("color4"), "#cba6f7")
    accent_fg = norm_color(on_primary, "#1e1e2e")
    window_bg = norm_color(wal.get("background") or bg, "#1e1e2e")
    view_bg = norm_color(wal.get("color0") or surface, "#181825")
    header_bg = norm_color(surface_alt or bg, "#11111b")
    fg_c = norm_color(wal.get("foreground") or fg, "#cdd6f4")
    muted_c = norm_color(wal.get("color8") or muted, "#9399b2")
    # Cores semânticas do pywal (erro, sucesso, aviso, link).
    error_c = norm_color(wal.get("color1"), "#f38ba8")
    success_c = norm_color(wal.get("color2"), "#a6e3a1")
    warning_c = norm_color(wal.get("color3"), "#f9e2af")
    link_c = norm_color(wal.get("color4") or primary, "#89b4fa")

    # Marcador usado para identificar arquivos gerados por este hook e não
    # sobrescrever personalizações manuais sem o marcador.
    marker = "/* hyprland-dynamic */"
    # Definições de cores GTK (libadwaita e GTK3/4) baseadas nas variáveis acima.
    css = f"""{marker}
@define-color accent_color {accent};
@define-color accent_bg_color {accent};
@define-color accent_fg_color {accent_fg};
@define-color window_bg_color {window_bg};
@define-color window_fg_color {fg_c};
@define-color view_bg_color {view_bg};
@define-color view_fg_color {fg_c};
@define-color headerbar_bg_color {header_bg};
@define-color headerbar_fg_color {fg_c};
@define-color card_bg_color {view_bg};
@define-color card_fg_color {fg_c};
@define-color popover_bg_color {view_bg};
@define-color popover_fg_color {fg_c};
@define-color sidebar_bg_color {view_bg};
@define-color sidebar_fg_color {fg_c};
@define-color dialog_bg_color {window_bg};
@define-color dialog_fg_color {fg_c};
@define-color theme_bg_color {window_bg};
@define-color theme_fg_color {fg_c};
@define-color theme_base_color {view_bg};
@define-color theme_text_color {fg_c};
@define-color theme_selected_bg_color {accent};
@define-color theme_selected_fg_color {accent_fg};
@define-color insensitive_bg_color {header_bg};
@define-color insensitive_fg_color {muted_c};
@define-color borders {muted_c};
@define-color error_color {error_c};
@define-color success_color {success_c};
@define-color warning_color {warning_c};
@define-color link_color {link_c};
"""
    # gtk.css importa o colors.css do KDE e o nosso arquivo dinâmico.
    gtk_css = f"{marker}\n@import 'colors.css';\n@import 'hyprland-dynamic.css';\n"

    # Escreve os arquivos para GTK 3 e GTK 4.
    for version in ("gtk-3.0", "gtk-4.0"):
        directory = CONFIG / version
        try:
            directory.mkdir(parents=True, exist_ok=True)
            # CSS dinâmico com as cores atuais.
            (directory / "hyprland-dynamic.css").write_text(css, encoding="utf-8")
            # Atualiza gtk.css apenas se ainda não foi personalizado pelo usuário.
            target = directory / "gtk.css"
            if target.exists():
                current = target.read_text(encoding="utf-8", errors="ignore").strip()
                if current and marker not in current and current != "@import 'colors.css';":
                    # Mantém personalizações manuais do usuário.
                    continue
            target.write_text(gtk_css, encoding="utf-8")
        except OSError:
            # Ignora falhas de permissão/IO para não interromper o hook.
            continue


def write_vesktop_css(
    primary: str | None,
    on_primary: str | None,
    bg: str | None,
    surface: str | None,
    surface_alt: str | None,
    fg: str | None,
    muted: str | None,
) -> None:
    """Gera o QuickCSS do Vesktop (Discord) com as cores do esquema atual."""
    quick_css = CONFIG / "vesktop" / "settings" / "quickCss.css"
    marker = "/* hyprland-dynamic */"

    # Se o arquivo já existe e foi personalizado pelo usuário (sem o marcador),
    # não sobrescreve.
    if quick_css.exists():
        try:
            current = quick_css.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            return
        if current.strip() and marker not in current:
            # O usuário personalizou o QuickCSS: não sobrescreve.
            return

    # Normaliza as cores para o formato CSS.
    p = norm_color(primary, "#cba6f7")
    op = norm_color(on_primary, "#1e1e2e")
    b = norm_color(bg, "#1e1e2e")
    s = norm_color(surface, "#181825")
    sa = norm_color(surface_alt, "#11111b")
    f = norm_color(fg, "#cdd6f4")
    m = norm_color(muted, "#9399b2")

    # Variáveis do Discord/Vesktop sobrescritas com as cores do tema.
    css = f"""{marker}
:root {{
  --brand-experiment: {p} !important;
  --brand-experiment-560: {p} !important;
  --brand-experiment-600: {p} !important;
  --background-primary: {b} !important;
  --background-secondary: {s} !important;
  --background-secondary-alt: {sa} !important;
  --background-tertiary: {sa} !important;
  --background-floating: {s} !important;
  --channeltextarea-background: {s} !important;
  --text-normal: {f} !important;
  --text-muted: {m} !important;
  --interactive-normal: {f} !important;
  --interactive-hover: {f} !important;
  --interactive-active: {f} !important;
  --header-primary: {f} !important;
  --header-secondary: {m} !important;
}}
"""
    try:
        # Garante a pasta de configuração do Vesktop e grava o arquivo.
        quick_css.parent.mkdir(parents=True, exist_ok=True)
        quick_css.write_text(css, encoding="utf-8")
    except OSError:
        pass


# Executa o hook quando o arquivo é chamado diretamente pelo wrapper.
if __name__ == "__main__":
    apply_dynamic_scheme()
