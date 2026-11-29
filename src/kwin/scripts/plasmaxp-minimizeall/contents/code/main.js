/*
    Plasma XP - Win+M minimalizuje wszystkie okna, Win+Shift+M cofa to (jak w Windows XP).
    Na podstawie skryptu "minimizeall" z KWin (Thomas Lübking).
    SPDX-License-Identifier: GPL-2.0-or-later
*/

var xpMinimized = [];
var xpActive = null;

function relevant(w) {
    return w.normalWindow && w.minimizable && !w.skipTaskbar &&
        (!w.desktops.length || w.desktops.includes(workspace.currentDesktop)) &&
        (!w.activities.length || w.activities.includes(workspace.currentActivity));
}

function minimizeAll() {
    // od spodu do góry - przy cofaniu kolejność okien zostaje ta sama
    const list = workspace.stackingOrder.filter(w => relevant(w) && !w.minimized);
    if (!list.length) {
        return;
    }
    xpActive = workspace.activeWindow;
    xpMinimized = list;
    for (const w of list) {
        w.minimized = true;
    }
}

function undoMinimizeAll() {
    const alive = workspace.windowList();
    const list = xpMinimized.filter(w => alive.includes(w) && w.minimized);
    xpMinimized = [];
    for (const w of list) {
        w.minimized = false;
    }
    if (xpActive && alive.includes(xpActive) && !xpActive.minimized) {
        workspace.activeWindow = xpActive;
    }
    xpActive = null;
}

registerShortcut("PlasmaXP Minimize All", "Windows XP: minimalizuj wszystkie okna", "Meta+M", minimizeAll);
registerShortcut("PlasmaXP Undo Minimize All", "Windows XP: cofnij minimalizowanie wszystkich okien", "Meta+Shift+M", undoMinimizeAll);
