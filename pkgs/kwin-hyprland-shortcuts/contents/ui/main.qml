// Atalhos estilo Hyprland para KWin 6.
//
// Hyprland: bind = $mainMod SHIFT, N, movetoworkspace, N
// Move a janela ativa para o workspace N e troca para ele.
import QtQuick;
import org.kde.kwin;

Item {
    id: root;

    // Função auxiliar: move a janela ativa para o desktop de índice `index`.
    // Se `follow` for true, também muda o desktop atual para o destino.
    function moveActiveWindow(index, follow) {
        // Lista de desktops virtuais configurados no KWin (índices 0..4).
        const desktops = Workspace.desktops;
        // Ignora índices inválidos (ex.: menos de 5 desktops configurados).
        if (index < 0 || index >= desktops.length) {
            return;
        }
        // Pega a janela ativa; se não houver nenhuma, não faz nada.
        const win = Workspace.activeWindow;
        if (!win) {
            return;
        }
        // Desktop de destino escolhido pelo índice.
        const target = desktops[index];
        // Coloca a janela exclusivamente no desktop de destino.
        win.desktops = [target];
        // No modo "movetoworkspace", segue a janela para o workspace destino.
        if (follow) {
            Workspace.currentDesktop = target;
            Workspace.activeWindow = win;
        }
    }

    // Atalho: mover janela ativa para o workspace 1 e seguir.
    ShortcutHandler {
        name: "HyprlandMoveWindowToDesktop1";
        text: "Hyprland: Mover janela para workspace 1";
        sequence: "";
        onActivated: root.moveActiveWindow(0, true);
    }
    // Atalho: mover janela ativa para o workspace 2 e seguir.
    ShortcutHandler {
        name: "HyprlandMoveWindowToDesktop2";
        text: "Hyprland: Mover janela para workspace 2";
        sequence: "";
        onActivated: root.moveActiveWindow(1, true);
    }
    // Atalho: mover janela ativa para o workspace 3 e seguir.
    ShortcutHandler {
        name: "HyprlandMoveWindowToDesktop3";
        text: "Hyprland: Mover janela para workspace 3";
        sequence: "";
        onActivated: root.moveActiveWindow(2, true);
    }
    // Atalho: mover janela ativa para o workspace 4 e seguir.
    ShortcutHandler {
        name: "HyprlandMoveWindowToDesktop4";
        text: "Hyprland: Mover janela para workspace 4";
        sequence: "";
        onActivated: root.moveActiveWindow(3, true);
    }
    // Atalho: mover janela ativa para o workspace 5 e seguir.
    ShortcutHandler {
        name: "HyprlandMoveWindowToDesktop5";
        text: "Hyprland: Mover janela para workspace 5";
        sequence: "";
        onActivated: root.moveActiveWindow(4, true);
    }
}
