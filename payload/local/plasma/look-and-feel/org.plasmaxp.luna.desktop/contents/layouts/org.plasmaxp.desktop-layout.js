// Plasma XP - domyślny układ: pulpit z tapetą i pasek zadań XP na dole ekranu.
// Ten skrypt uruchamia plasmashell przy pierwszym starcie powłoki XP.

function fileUrl(path) {
    return path ? "file://" + path : "";
}

// applicationPath() w Plasmie 6.8 zwraca pusty ciąg dla programów z /usr/share,
// więc plik .desktop szukamy sami w typowych katalogach.
const appDirs = [
    userDataPath("data", "applications"),
    "/usr/local/share/applications",
    "/usr/share/applications",
    userDataPath("data", "flatpak/exports/share/applications"),
    "/var/lib/flatpak/exports/share/applications",
    "/var/lib/snapd/desktop/applications",
];

function appUrl(storageId) {
    if (!storageId || !applicationExists(storageId)) {
        return "";
    }
    const path = applicationPath(storageId);
    if (path) {
        return fileUrl(path);
    }
    for (const dir of appDirs) {
        if (fileExists(dir + "/" + storageId)) {
            return fileUrl(dir + "/" + storageId);
        }
    }
    return "";
}

// ---------------------------------------------------------------- pulpit
const wallpaper = userDataPath("data", "wallpapers/Windows XP/Bliss.jpg");
for (const desk of desktops()) {
    desk.wallpaperPlugin = "org.kde.image";
    desk.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    if (fileExists(wallpaper)) {
        desk.writeConfig("Image", fileUrl(wallpaper));
    }
    desk.writeConfig("FillMode", 2);
    desk.currentConfigGroup = ["General"];
    desk.writeConfig("arrangement", 1);   // ikony w kolumnach, od lewej (jak w XP)
    desk.writeConfig("alignment", 0);
    desk.writeConfig("iconSize", 2);      // 32 px
    desk.writeConfig("previews", false);
    desk.writeConfig("selectionMarkers", false);
}

// ---------------------------------------------------------------- pasek zadań
for (const p of panels()) {
    p.remove();
}

const panel = new Panel;
panel.location = "bottom";
panel.height = 30;
panel.floating = false;
panel.opacity = "opaque";
panel.hiding = "none";
panel.lengthMode = "fill";
panel.alignment = "left";

panel.addWidget("org.plasmaxp.start");

const quickLaunch = panel.addWidget("org.kde.plasma.quicklaunch");
const launchers = [];
const showDesktop = userDataPath("data", "applications/plasmaxp-show-desktop.desktop");
if (fileExists(showDesktop)) {
    launchers.push(fileUrl(showDesktop));
}
const browser = defaultApplication("browser", true);
if (browser) {
    const url = appUrl(browser);
    if (url) {
        launchers.push(url);
    }
}
for (const player of ["vlc.desktop", "org.kde.haruna.desktop", "org.kde.elisa.desktop", "org.kde.dragonplayer.desktop"]) {
    const url = appUrl(player);
    if (url) {
        launchers.push(url);
        break;
    }
}
quickLaunch.currentConfigGroup = ["General"];
quickLaunch.writeConfig("launcherUrls", launchers);
quickLaunch.writeConfig("maxSectionCount", 1);
quickLaunch.writeConfig("showLauncherNames", false);
quickLaunch.writeConfig("enablePopup", false);

panel.addWidget("org.plasmaxp.taskbar");
panel.addWidget("org.plasmaxp.traystart");
panel.addWidget("org.kde.plasma.systemtray");
panel.addWidget("org.plasmaxp.clock");
