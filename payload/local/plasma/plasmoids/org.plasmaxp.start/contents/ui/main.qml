/*
    XP Start - przycisk i menu Start w stylu Windows XP
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.sessions as Sessions

import "../code/strings.js" as Str

PlasmoidItem {
    id: kicker

    // nazwa "kicker" jest używana przez komponenty skopiowane z apletu Kicker
    property bool menuOpen: false
    property double lastClosed: 0
    signal reset
    signal modelRefreshed

    readonly property Component itemListDialogComponent: Component {
        ItemListDialog {}
    }

    // Menu Start to osobne okno (StartMenuDialog), więc aplet nie ma reprezentacji "kompaktowej"
    // i "pełnej". Klawisz Win (activated) zawsze rozwija aplet (PlasmoidItem w libplasma 6.8);
    // z pustym fullRepresentation Plasma pokazywała wtedy obok menu puste okienko (biały
    // prostokąt). Bez fullRepresentation libplasma traktuje bezpośrednią zawartość apletu jako
    // jedyny wygląd (appletquickitem.cpp) - więc przycisk start jest tu zwykłym dzieckiem.
    compactRepresentation: null
    fullRepresentation: null

    Layout.minimumWidth: startButton.Layout.minimumWidth
    Layout.preferredWidth: startButton.Layout.preferredWidth
    Layout.maximumWidth: startButton.Layout.maximumWidth
    Layout.fillHeight: true

    StartButton {
        id: startButton
        anchors.fill: parent
    }

    Plasmoid.icon: "start-here-kde"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    toolTipMainText: ""
    toolTipSubText: ""

    function openMenu() {
        if (!menuDialog) {
            return;
        }
        menuDialog.visible = true;
        menuOpen = true;
        menuDialog.requestActivate();
    }
    function closeMenu() {
        menuOpen = false;
        if (menuDialog) {
            menuDialog.visible = false;
        }
    }
    function toggleMenu() {
        if (menuDialog?.visible) {
            closeMenu();
        } else if (Date.now() - lastClosed > 300) {
            // kliknięcie przycisku zamyka menu przez utratę fokusu - nie otwieraj go od razu ponownie
            openMenu();
        }
    }

    function shellQuote(s) {
        return "'" + String(s).replace(/'/g, "'\\''") + "'";
    }
    // Uruchamia polecenie przez skrypt pomocniczy xp-run (mapuje też nazwy z XP, np. notepad).
    function run(cmd) {
        executable.exec('"$HOME/.local/bin/xp-run" ' + shellQuote(cmd));
    }

    // ------------------------------------------------ przypinanie (xp-pin)
    // programy przypięte do paska zadań (ścieżki plików .desktop z Szybkiego uruchamiania)
    property var taskbarPins: []

    function desktopFileName(target) {
        let s = String(target);
        try {
            s = decodeURIComponent(s);
        } catch (e) {}
        return s.split(/[\/:]/).pop();
    }
    function isPinnedToTaskbar(target) {
        const name = desktopFileName(target);
        return name !== "" && taskbarPins.some(p => desktopFileName(p) === name);
    }
    function refreshTaskbarPins() {
        executable.exec('"$HOME/.local/bin/xp-pin" taskbar-list', out => {
            kicker.taskbarPins = out.split("\n").filter(l => l !== "");
        });
    }
    function xpAction(actionId, target) {
        const pin = '"$HOME/.local/bin/xp-pin" ';
        if (actionId === "_xp_taskbar_add") {
            executable.exec(pin + "taskbar-add " + shellQuote(target), () => refreshTaskbarPins());
        } else if (actionId === "_xp_taskbar_remove") {
            executable.exec(pin + "taskbar-remove " + shellQuote(target), () => refreshTaskbarPins());
        } else if (actionId === "_xp_desktop") {
            executable.exec(pin + "desktop " + shellQuote(target));
        }
    }

    // programy przypięte do menu Start (górna część lewej kolumny)
    readonly property Kicker.SimpleFavoritesModel pinnedFavorites: Kicker.SimpleFavoritesModel {
        favorites: Plasmoid.configuration.favoriteApps
        onFavoritesChanged: Plasmoid.configuration.favoriteApps = favorites
        onCountChanged: kicker.menuDialog?.updateMfu()
    }

    Connections {
        target: Plasmoid
        function onActivated() {
            kicker.toggleMenu();
        }
    }

    // Okna menu Start i "Uruchom" tworzone na nowo po zmianie zestawu ekranów (monitor wyłączony,
    // uśpiony albo odłączony i podłączony ponownie). Po takiej zmianie stare okno menu przestawało się
    // pokazywać - wywołanie menu nie tworzyło żadnego okna, dopiero restart powłoki pomagał (30.10.2026).
    readonly property var menuDialog: menuLoader.item
    readonly property var runDialog: runLoader.item

    Loader {
        id: menuLoader
        sourceComponent: StartMenuDialog {
            onVisibleChanged: {
                if (!visible) {
                    kicker.menuOpen = false;
                    kicker.lastClosed = Date.now();
                    kicker.reset();
                }
            }
        }
    }

    Loader {
        id: runLoader
        sourceComponent: RunDialog {}
    }

    Connections {
        target: Qt.application
        function onScreensChanged() {
            screensChangedTimer.restart();
        }
    }
    Timer {
        id: screensChangedTimer
        // zaczekaj, aż Plasma ustawi panele na nowym ekranie
        interval: 1500
        onTriggered: {
            if (kicker.menuOpen) {
                kicker.closeMenu();
            }
            menuLoader.active = false;
            menuLoader.active = true;
            runLoader.active = false;
            runLoader.active = true;
        }
    }

    Kicker.RootModel {
        id: rootModel

        autoPopulate: false
        appNameFormat: 0
        flat: false
        sorted: true
        showSeparators: false
        showRootSeparator: false
        appletInterface: kicker
        showAllApps: false
        showAllAppsCategorized: true
        showTopLevelItems: true
        showRecentApps: false
        showRecentDocs: false
        showRecentFolders: false
        showPowerSession: false
        showFavoritesPlaceholder: false
        highlightNewlyInstalledApps: false

        Component.onCompleted: refresh()
    }

    // wyszukiwanie po wpisaniu tekstu w otwartym menu (te same wtyczki co w Kickerze)
    Kicker.RunnerModel {
        id: runnerModel
        appletInterface: kicker
        favoritesModel: kicker.pinnedFavorites
        mergeResults: true
        runners: ["krunner_services", "krunner_systemsettings", "krunner_placesrunner", "krunner_recentdocuments", "baloosearch", "locations",
                  "krunner_sessions", "krunner_powerdevil", "calculator", "unitconverter"]
    }

    Kicker.RecentUsageModel {
        id: frequentApps
        shownItems: Kicker.RecentUsageModel.OnlyApps
        ordering: Kicker.RecentUsageModel.Popular
    }

    Kicker.RecentUsageModel {
        id: recentDocs
        shownItems: Kicker.RecentUsageModel.OnlyDocs
        ordering: Kicker.RecentUsageModel.Recent
    }

    Kicker.DragHelper {
        id: dragHelper
        dragIconSize: Kirigami.Units.iconSizes.medium
    }

    Kicker.ProcessRunner {
        id: processRunner
    }

    Sessions.SessionManagement {
        id: sessionManagement
    }

    ActionMenu {
        id: actionMenu
    }

    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        property var callbacks: ({})
        onNewData: (sourceName, data) => {
            const callback = callbacks[sourceName];
            delete callbacks[sourceName];
            disconnectSource(sourceName);
            if (callback) {
                callback(data["stdout"] || "");
            }
        }
        function exec(cmd, callback) {
            if (callback) {
                callbacks[cmd] = callback;
            }
            connectSource(cmd);
        }
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18nc("@action:inmenu launches kmenuedit", "Edit Applications…")
            icon.name: "kmenuedit"
            visible: Plasmoid.immutability !== PlasmaCore.Types.SystemImmutable
            onTriggered: processRunner.runMenuEditor()
        }
    ]

    Component.onCompleted: {
        rootModel.refreshed.connect(modelRefreshed);
    }
}
