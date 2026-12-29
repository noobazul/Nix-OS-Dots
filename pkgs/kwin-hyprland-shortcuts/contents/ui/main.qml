// Atalhos estilo Hyprland para KWin 6.
//
// Hyprland: bind = $mainMod SHIFT, N, movetoworkspace, N
// Move a janela ativa para o workspace N e troca para ele.
import QtQuick;
import org.kde.kwin;

Item {
    id: root;

    function moveActiveWindow(index, follow) {
        const desktops = Workspace.desktops;
        if (index < 0 || index >= desktops.length) {
            return;
        }
        const win = Workspace.activeWindow;
        if (!win) {
            return;
        }
        const target = desktops[index];
        win.desktops = [target];
        if (follow) {
            Workspace.currentDesktop = target;
            Workspace.activeWindow = win;
        }
    }

    ShortcutHandler {
        name: "HyprlandMoveWindowToDesktop1";
        text: "Hyprland: Mover janela para workspace 1";
        sequence: "";
        onActivated: root.moveActiveWindow(0, true);
    }
    ShortcutHandler {
        name: "HyprlandMoveWindowToDesktop2";
        text: "Hyprland: Mover janela para workspace 2";
        sequence: "";
        onActivated: root.moveActiveWindow(1, true);
    }
    ShortcutHandler {
        name: "HyprlandMoveWindowToDesktop3";
        text: "Hyprland: Mover janela para workspace 3";
        sequence: "";
        onActivated: root.moveActiveWindow(2, true);
    }
    ShortcutHandler {
        name: "HyprlandMoveWindowToDesktop4";
        text: "Hyprland: Mover janela para workspace 4";
        sequence: "";
        onActivated: root.moveActiveWindow(3, true);
    }
    ShortcutHandler {
        name: "HyprlandMoveWindowToDesktop5";
        text: "Hyprland: Mover janela para workspace 5";
        sequence: "";
        onActivated: root.moveActiveWindow(4, true);
    }
}
