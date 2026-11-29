// Teksty interfejsu Plasma XP. Instalator ustawia język w linii poniżej ("pl", "en"
// albo "auto" - według języka systemu; tak jest w paczkach ze sklepu KDE).
.pragma library

var lang = "auto";

// Wariant kolorystyczny: "luna" (niebieski) albo "zune" (czarny motyw Zune dla XP, Microsoft 2006).
// Ustawia go polecenie xp-variant. Kolory Zune wg xfce-winxp-tc themes/zune (scheme, start-menu.scss).
var variant = "luna";

var palette = {
    luna: { frame: "#1c5ed6", frameBorder: "#0b46b9", left: "#ffffff", leftText: "#000000", subText: "#7f7f7f",
            hover: "#316ac5", hoverText: "#ffffff", right: "#d3e5fa", rightText: "#00136b", rightLine: "#95bdee",
            sepDark: "#c5c2b8", sepLight: "#9cbbea", userShadow: "#0d3290",
            // wysuwane menu (Wszystkie programy): xfce-winxp-tc scheme MENU_BG/MENU_FG, menu.scss $menu_borders_color
            menu: "#ffffff", menuText: "#000000", menuBorder: "#aca889" },
    zune: { frame: "#3c3c3c", frameBorder: "#000000", left: "#2f2f2f", leftText: "#ffffff", subText: "#a2aaae",
            hover: "#bebebe", hoverText: "#000000", right: "#666666", rightText: "#ffffff", rightLine: "#4a4a4a",
            sepDark: "#555555", sepLight: "#7a7a7a", userShadow: "#000000",
            menu: "#ffffff", menuText: "#000000", menuBorder: "#aca889" }
};

function c(key) {
    var p = palette[variant] || palette.luna;
    return p[key];
}

var table = {
    start: { pl: "start", en: "start" },
    internet: { pl: "Internet", en: "Internet" },
    email: { pl: "Poczta e-mail", en: "E-mail" },
    allPrograms: { pl: "Wszystkie programy", en: "All Programs" },
    myDocuments: { pl: "Moje dokumenty", en: "My Documents" },
    myRecent: { pl: "Moje bieżące dokumenty", en: "My Recent Documents" },
    myPictures: { pl: "Moje obrazy", en: "My Pictures" },
    myMusic: { pl: "Moja muzyka", en: "My Music" },
    myComputer: { pl: "Mój komputer", en: "My Computer" },
    myNetwork: { pl: "Moje miejsca sieciowe", en: "My Network Places" },
    controlPanel: { pl: "Panel sterowania", en: "Control Panel" },
    programAccess: { pl: "Ustaw dostęp do programów i ich domyślne ustawienia", en: "Set Program Access and Defaults" },
    connectTo: { pl: "Połącz z", en: "Connect To" },
    printers: { pl: "Drukarki i faksy", en: "Printers and Faxes" },
    help: { pl: "Pomoc i obsługa techniczna", en: "Help and Support" },
    search: { pl: "Wyszukaj", en: "Search" },
    run: { pl: "Uruchom...", en: "Run..." },
    logOff: { pl: "Wyloguj", en: "Log Off" },
    turnOff: { pl: "Wyłącz komputer", en: "Turn Off Computer" },
    // okno Uruchamianie
    runTitle: { pl: "Uruchamianie", en: "Run" },
    runText: { pl: "Wpisz nazwę programu, folderu, dokumentu lub zasobu internetowego, a zostanie on otwarty.",
               en: "Type the name of a program, folder, document, or Internet resource, and it will be opened for you." },
    open: { pl: "Otwórz:", en: "Open:" },
    ok: { pl: "OK", en: "OK" },
    cancel: { pl: "Anuluj", en: "Cancel" },
    browse: { pl: "Przeglądaj...", en: "Browse..." },
    // pasek zadań
    restore: { pl: "Przywróć", en: "Restore" },
    move: { pl: "Przenieś", en: "Move" },
    size: { pl: "Rozmiar", en: "Size" },
    minimize: { pl: "Minimalizuj", en: "Minimize" },
    maximize: { pl: "Maksymalizuj", en: "Maximize" },
    close: { pl: "Zamknij", en: "Close" },
    closeGroup: { pl: "Zamknij grupę", en: "Close Group" },
    minimizeGroup: { pl: "Minimalizuj grupę", en: "Minimize Group" },
    cascade: { pl: "Kaskadowo", en: "Cascade Windows" },
    tileH: { pl: "Sąsiadująco poziomo", en: "Tile Windows Horizontally" },
    tileV: { pl: "Sąsiadująco pionowo", en: "Tile Windows Vertically" },
    // okna wylogowania / wyłączania
    logOffTitle: { pl: "Wylogowywanie", en: "Log Off" },
    switchUser: { pl: "Przełącz użytkownika", en: "Switch User" },
    turnOffTitle: { pl: "Wyłączanie komputera", en: "Turn off computer" },
    standBy: { pl: "Stan wstrzymania", en: "Stand By" },
    hibernate: { pl: "Hibernacja", en: "Hibernate" },
    shutDown: { pl: "Wyłącz", en: "Turn Off" },
    restart: { pl: "Uruchom ponownie", en: "Restart" },
    // ekran powitalny
    welcome: { pl: "witaj", en: "welcome" },
    toBegin: { pl: "Aby rozpocząć, kliknij nazwę użytkownika", en: "To begin, click your user name" },
    typePassword: { pl: "Wpisz hasło", en: "Type your password" },
    afterLogon: { pl: "Po zalogowaniu można dodawać lub zmieniać konta.\nPrzejdź do Panelu sterowania i kliknij Konta użytkowników.",
                  en: "After you log on, you can add or change accounts.\nJust go to Control Panel and click User Accounts." },
    turnOffComputer: { pl: "Wyłącz komputer", en: "Turn off computer" },
    wrongPassword: { pl: "Hasło jest nieprawidłowe. Spróbuj ponownie.", en: "Did you forget your password? Please type it again." },
    locked: { pl: "Ten komputer jest zablokowany", en: "This computer is locked" },
    loadingSettings: { pl: "Wczytywanie ustawień osobistych...", en: "Loading your personal settings..." },
    capsLock: { pl: "Klawisz Caps Lock jest włączony", en: "Caps Lock is on" },
    pleaseWait: { pl: "Proszę czekać...", en: "Please wait..." },
    forgotTitle: { pl: "Czy nie pamiętasz hasła?", en: "Did you forget your password?" },
    forgotText: { pl: "Wpisz ponownie hasło.\nUpewnij się, że używasz poprawnie wielkich i małych liter.",
                  en: "Please type your password again.\nBe sure to use the correct uppercase and lowercase letters." },
    capsLockText: { pl: "Włączony klawisz Caps Lock może spowodować nieprawidłowe wprowadzenie hasła.\n\nPrzed wprowadzeniem hasła naciśnij klawisz Caps Lock, aby go wyłączyć.",
                    en: "Having Caps Lock on may cause you to enter your password incorrectly.\n\nYou should press Caps Lock to turn it off before entering your password." },
    unlock: { pl: "Odblokuj", en: "Unlock" },
    // menu kontekstowe programów, wyszukiwanie
    openItem: { pl: "Otwórz", en: "Open" },
    pinStart: { pl: "Przypnij do menu Start", en: "Pin to Start menu" },
    unpinStart: { pl: "Odepnij od menu Start", en: "Unpin from Start menu" },
    pinTaskbar: { pl: "Przypnij do paska zadań", en: "Pin to taskbar" },
    unpinTaskbar: { pl: "Odepnij od paska zadań", en: "Unpin from taskbar" },
    addDesktop: { pl: "Utwórz skrót na pulpicie", en: "Create shortcut on desktop" },
    searchPrograms: { pl: "Szukaj programów i plików", en: "Search programs and files" },
    noResults: { pl: "Brak wyników", en: "No items match your search" },
    searching: { pl: "Wyszukiwanie...", en: "Searching..." },
    // ustawienia (Właściwości paska zadań i menu Start)
    cfgGeneral: { pl: "Ogólne", en: "General" },
    cfgStartMenu: { pl: "Menu Start", en: "Start menu" },
    cfgProgramsCount: { pl: "Liczba programów w menu Start:", en: "Number of programs on Start menu:" },
    cfgShowOnStart: { pl: "Pokaż w menu Start:", en: "Show on Start menu:" },
    cfgTaskbar: { pl: "Pasek zadań", en: "Taskbar" },
    cfgGroup: { pl: "Grupuj podobne przyciski paska zadań", en: "Group similar taskbar buttons" },
    cfgOnlyScreen: { pl: "Pokazuj tylko okna z tego ekranu", en: "Show only windows from this screen" },
    cfgButtonWidth: { pl: "Szerokość przycisku okna:", en: "Window button width:" },
    showDesktop: { pl: "Pokaż pulpit", en: "Show the Desktop" },
    taskManager: { pl: "Menedżer zadań", en: "Task Manager" },
    clockTip: { pl: "", en: "" },
    clockSettings: { pl: "Zmień ustawienia daty i godziny…", en: "Change date and time settings…" },
    clockDayOff: { pl: "Dzień wolny od pracy", en: "Public holiday" },
    clockToday: { pl: "Dzisiaj", en: "Today" }
};

function currentLang() {
    if (lang !== "auto") {
        return lang;
    }
    return Qt.locale().name.indexOf("pl") === 0 ? "pl" : "en";
}

function t(key) {
    var e = table[key];
    if (!e) {
        return key;
    }
    var l = currentLang();
    return e[l] !== undefined ? e[l] : e.en;
}
