/*
    Tło obszaru powiadomień XP.
    Aplet rysuje lewą krawędź zasobnika i jasnoniebieskie tło sięgające w prawo
    pod zasobnik systemowy i zegar (elementy panelu nie są przycinane).
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

import "../code/xpicons.js" as XpIcons

PlasmoidItem {
    id: root

    readonly property real s: Math.max(1, height / 30)

    // Motyw Plasmy ma jeden kolor tekstu dla panelu i okienek (w LunaXP ciemny, bo okienka są
    // jasne), więc ikony zasobnika systemowego byłyby ciemne na niebieskim tle. Tak jak robi to
    // widżet Panel Colorizer: odszukaj w panelu sąsiedni zasobnik i ustaw jego ikonom biały
    // kolor - tylko w panelu, okienka zasobnika zostają bez zmian.
    readonly property color trayForeground: "#ffffff"

    function panelLayout() {
        let candidate = root.parent;
        while (candidate) {
            if (candidate instanceof GridLayout) {
                return candidate;
            }
            candidate = candidate.parent;
        }
        return null;
    }
    // jasny motyw Plasmy (LunaXP) ma ciemny tekst - wtedy ikony programów też są ciemne
    readonly property bool darkThemeText: Kirigami.Theme.textColor.hslLightness < 0.5

    // aplety Plasmy podają nazwę ikony wprost, programy (StatusNotifierItem) dają gotową ikonę,
    // a jej nazwa jest w modelu elementu zasobnika
    function iconInfo(icon) {
        if (typeof icon.source === "string") {
            return { name: icon.source, app: false };
        }
        for (let p = icon.parent, i = 0; p && i < 8; p = p.parent, ++i) {
            if (p.model && typeof p.model.IconName === "string") {
                return { name: p.model.IconName, app: true };
            }
        }
        return { name: "", app: true };
    }
    function recolor(item, depth) {
        if (!item || depth > 40) {
            return;
        }
        const kids = item.visibleChildren;
        for (let i = 0; i < kids.length; ++i) {
            const child = kids[i];
            if (child instanceof Kirigami.Icon) {
                // ikony z odpowiednikiem w XP są kolorowymi PNG (xp-assets, XpIcons.colored) i zostają bez zmian
                const info = iconInfo(child);
                const base = info.name.replace(/-symbolic$/, "");
                const xp = XpIcons.colored[info.name] === true || XpIcons.colored[base] === true;
                const mono = XpIcons.recolorable[base] === true;
                let mask = false;
                if (!info.app) {
                    // ikony Breeze przyjmują kolor ikony (motyw Luna-XP ma FollowsColorScheme=true);
                    // nieznane jednokolorowe ikony "-symbolic" bez arkusza kolorów - biała maska
                    // (jak opcja "force mask" w Panel Colorizer)
                    if (child.color !== root.trayForeground) {
                        child.color = root.trayForeground;
                    }
                    mask = info.name.endsWith("-symbolic") && !xp && !mono;
                } else {
                    // ikonę programu Plasma koloruje paletą motywu (StatusNotifierItemSource), przy jasnym
                    // motywie na ciemno - jednokolorowe ikony Breeze rysuj wtedy białą maską
                    mask = root.darkThemeText && !xp && mono;
                }
                if (mask) {
                    if (child.color !== root.trayForeground) {
                        child.color = root.trayForeground;
                    }
                    if (!child.isMask) {
                        child.isMask = true;
                    }
                }
            } else if (child instanceof Text && child.color !== root.trayForeground) {
                child.color = root.trayForeground;
            }
            recolor(child, depth + 1);
        }
    }
    Timer {
        // zasobnik dokłada ikony w trakcie pracy (nowe programy), więc co jakiś czas sprawdź ponownie
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            const layout = root.panelLayout();
            if (!layout) {
                return;
            }
            for (let i = 0; i < layout.children.length; ++i) {
                const child = layout.children[i];
                if (child.applet?.plasmoid?.pluginName === "org.kde.plasma.systemtray") {
                    root.recolor(child, 0);
                }
            }
        }
    }

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    // z oryginalną krawędzią (17 px) albo z rysowaną (9 px)
    readonly property int edgeWidth: Math.round((xpEdgeProbe.status === Image.Ready ? 17 : 9) * s)
    // całkowita skala grafiki XP (przy wyższym panelu bez rozmycia)
    readonly property int k: Math.max(1, Math.round(s))
    Layout.minimumWidth: edgeWidth
    Layout.maximumWidth: edgeWidth
    Layout.preferredWidth: edgeWidth

    Image {
        id: xpEdgeProbe
        visible: false
        source: Qt.resolvedUrl("../images/xp/taskband_tray_horz.png")
    }
    Layout.fillHeight: true

    fullRepresentation: Item {
        anchors.fill: parent

        // oryginalna grafika obszaru powiadomień, cięta jak w xfce-winxp-tc
        // (themes/luna/blue/gtk-3.0/styling/systray.scss: border-image 5 0 3 16): lewa krawędź 16 px,
        // górny pas 5 px i dolny 3 px biegną pod całym zasobnikiem i zegarem, środek jest tłem
        BorderImage {
            id: xpEdge
            x: 0; y: 0
            // przy wyższym panelu cała grafika jest powiększana k razy
            width: 4000 / root.k
            height: parent.height / root.k
            scale: root.k
            transformOrigin: Item.TopLeft
            source: Qt.resolvedUrl("../images/xp/taskband_tray_horz.png")
            border { left: 16; top: 5; bottom: 3; right: 0 }
            horizontalTileMode: BorderImage.Stretch
            verticalTileMode: BorderImage.Stretch
            visible: status === BorderImage.Ready
        }

        Rectangle {
            id: trayBackground
            visible: !xpEdge.visible
            x: 0
            y: 0
            width: 4000
            height: parent.height
            gradient: Gradient {
            GradientStop { position: 0.000; color: "#0c59b9" }
            GradientStop { position: 0.060; color: "#139ee9" }
            GradientStop { position: 0.100; color: "#18b5f2" }
            GradientStop { position: 0.140; color: "#139beb" }
            GradientStop { position: 0.190; color: "#1290e8" }
            GradientStop { position: 0.630; color: "#0d8dea" }
            GradientStop { position: 0.810; color: "#0d9ff1" }
            GradientStop { position: 0.880; color: "#0f9eed" }
            GradientStop { position: 0.910; color: "#119be9" }
            GradientStop { position: 0.940; color: "#1392e2" }
            GradientStop { position: 0.970; color: "#137ed7" }
            GradientStop { position: 1.000; color: "#095bc9" }
            }
        }
        // lewa krawędź: ciemna linia i jasna poświata
        Rectangle {
            visible: !xpEdge.visible
            x: 0; y: 0; width: 1; height: parent.height
            color: "#1042af"
        }
        Rectangle {
            visible: !xpEdge.visible
            x: 1; y: 0; width: 1; height: parent.height
            color: "#18bbff"
            opacity: 0.85
        }
        Rectangle {
            visible: !xpEdge.visible
            x: 2; y: 0; width: 1; height: parent.height
            color: "#18bbff"
            opacity: 0.3
        }
    }
}
