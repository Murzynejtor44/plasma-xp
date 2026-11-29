#!/usr/bin/env bash
# =============================================================================
#  Plasma XP - instalator wyglądu Windows XP dla KDE Plasma 6 (Wayland)
#
#  Użycie:   ./install.sh            (wszystko, zapyta o hasło sudo)
#            ./install.sh --no-system   (bez ekranu logowania i rozruchu)
#            ./install.sh --lang en     (angielskie napisy)
#            ./install.sh --yes         (bez pytań, wartości domyślne)
#  Odinstalowanie:  ./uninstall.sh
# =============================================================================
set -uo pipefail

HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
PAYLOAD="$HERE/payload"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN="$HOME/.local/bin"
STATE="$DATA/plasma-xp"
BACKUP="$STATE/backup"
MANIFEST="$STATE/manifest"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/plasma-xp"

ICONS_COMMIT="24e95ad2b12c55dd11883ee7066525527d944039"   # B00merang-Artwork/Windows-XP (GPL-2.0)
GTK_COMMIT="7637830906823af40a3cd7e7079be753d8b7d679"     # B00merang-Project/Windows-XP (GPL-3.0)
COREFONTS="trebuc32 verdan32 arial32 courie32 times32 georgi32 comic32 impact32 andale32"

LANG_XP=""
DO_SYSTEM=1
SYSTEM_ONLY=0
ASSUME_YES=0
EXTRA_APPS=1

# ----------------------------------------------------------------- pomocnicze
c_blue=$'\e[1;34m'; c_green=$'\e[1;32m'; c_yellow=$'\e[1;33m'; c_red=$'\e[1;31m'; c_off=$'\e[0m'
step()  { printf '\n%s==>%s %s\n' "$c_blue" "$c_off" "$*"; }
ok()    { printf '    %s✓%s %s\n' "$c_green" "$c_off" "$*"; }
warn()  { printf '    %s!%s %s\n' "$c_yellow" "$c_off" "$*"; }
die()   { printf '%sBłąd:%s %s\n' "$c_red" "$c_off" "$*" >&2; exit 1; }
have()  { command -v "$1" >/dev/null 2>&1; }
# grupy zagnieżdżone zapisuje się jako "a][b][c"
_groups() { local g="$1" IFS=$'\x1f'; local parts; parts="${g//][/$'\x1f'}"; for x in $parts; do printf -- '--group\x1f%s\x1f' "$x"; done; }
kw()    { local IFS=$'\x1f'; kwriteconfig6 --file "$1" $(_groups "$2") --key "$3" "$4"; }
kwn()   { local IFS=$'\x1f'; kwriteconfig6 --notify --file "$1" $(_groups "$2") --key "$3" "$4"; }

ask() {   # ask "pytanie" domyślna(t/n)
    local q="$1" def="${2:-t}" ans
    if [ "$ASSUME_YES" = 1 ]; then [ "$def" = t ]; return; fi
    local hint="[T/n]"; [ "$def" = n ] && hint="[t/N]"
    read -r -p "    $q $hint " ans || true
    ans="${ans:-$def}"
    [[ "$ans" =~ ^[tTyY] ]]
}

usage() {
    sed -n '3,11p' "$0" | sed 's/^# \{0,1\}//'
    exit 0
}

while [ $# -gt 0 ]; do
    case "$1" in
        --lang) LANG_XP="${2:-pl}"; shift ;;
        --lang=*) LANG_XP="${1#*=}" ;;
        --no-system) DO_SYSTEM=0 ;;
        --system-only) SYSTEM_ONLY=1 ;;
        --no-apps) EXTRA_APPS=0 ;;
        -y|--yes) ASSUME_YES=1 ;;
        -h|--help) usage ;;
        *) die "nieznana opcja: $1" ;;
    esac
    shift
done

# -------------------------------------------------------------- sprawdzenia
preflight() {
    [ "$(id -u)" -ne 0 ] || die "uruchom instalator jako zwykły użytkownik (bez sudo) - o hasło zapyta sam."
    [ -d "$PAYLOAD/local" ] || die "brak katalogu payload/ - pobierz pełne repozytorium."
    for c in kwriteconfig6 kreadconfig6 qdbus6 plasma-apply-colorscheme plasma-apply-desktoptheme plasmashell; do
        have "$c" || die "brak polecenia '$c' - czy to KDE Plasma 6?"
    done
    local ver
    ver="$(plasmashell --version 2>/dev/null | awk '{print $2}')"
    ok "KDE Plasma ${ver:-?}, sesja: ${XDG_SESSION_TYPE:-?}"
    case "$ver" in 6.*) ;; *) warn "Plasma XP jest przygotowana dla Plasmy 6 (masz: ${ver:-nieznana})" ;; esac
    if [ "${XDG_SESSION_TYPE:-}" != "wayland" ]; then
        warn "Sesja nie jest Waylandem - Plasma 6.8 wspiera już tylko Wayland, ale instalacja i tak zadziała."
    fi
}

choose_language() {
    if [ -z "$LANG_XP" ]; then
        if [ "$ASSUME_YES" = 1 ]; then
            LANG_XP=pl
        else
            echo
            echo "    Język napisów XP (menu Start, okna, ekran powitalny):"
            echo "      1) polski   (domyślnie)"
            echo "      2) English"
            local a; read -r -p "    Wybór [1]: " a || true
            case "$a" in 2|en|EN) LANG_XP=en ;; *) LANG_XP=pl ;; esac
        fi
    fi
    case "$LANG_XP" in pl|en) ;; *) die "nieobsługiwany język: $LANG_XP (pl/en)";; esac
    ok "język: $LANG_XP"
}

# ------------------------------------------------------------ kopia zapasowa
CONFIG_FILES=(kdeglobals kwinrc plasmarc plasmashellrc kscreenlockerrc ksplashrc kcminputrc
    kglobalshortcutsrc khotkeysrc dolphinrc konsolerc ksmserverrc plasmanotifyrc breezerc
    kded5rc kded6rc Trolltech.conf gtk-3.0/settings.ini gtk-4.0/settings.ini gtkrc-2.0
    xsettingsd/xsettingsd.conf kxkbrc kaccessrc klaunchrc)

backup_configs() {
    step "Kopia zapasowa obecnych ustawień"
    if [ -f "$BACKUP/.complete" ]; then
        ok "kopia z pierwszej instalacji już istnieje ($BACKUP) - zostawiam ją"
        return
    fi
    mkdir -p "$BACKUP/config"
    : > "$BACKUP/missing"
    local f
    for f in "${CONFIG_FILES[@]}"; do
        if [ -e "$CONF/$f" ]; then
            mkdir -p "$BACKUP/config/$(dirname "$f")"
            cp -a "$CONF/$f" "$BACKUP/config/$f"
        else
            echo "$f" >> "$BACKUP/missing"
        fi
    done
    [ -e "$HOME/.gtkrc-2.0" ] && cp -a "$HOME/.gtkrc-2.0" "$BACKUP/gtkrc-2.0.home"
    [ -e "$HOME/.face.icon" ] && cp -a "$HOME/.face.icon" "$BACKUP/face.icon"
    date > "$BACKUP/.complete"
    ok "zapisano w $BACKUP"
}

# ----------------------------------------------------------- kopiowanie plików
install_tree() {   # install_tree <źródło> <cel>  - kopiuje i zapisuje listę plików
    local src="$1" dst="$2" f rel
    while IFS= read -r -d '' f; do
        rel="${f#"$src"/}"
        mkdir -p "$dst/$(dirname "$rel")"
        cp -fP "$f" "$dst/$rel"
        echo "$dst/$rel" >> "$MANIFEST"
    done < <(find "$src" \( -type f -o -type l \) -print0)
}

install_payload() {
    step "Instalowanie motywów, plazmoidów, tapet i dźwięków"
    mkdir -p "$STATE" "$BIN"
    touch "$MANIFEST"
    # stare wersje pakietów QML usuń w całości (pliki mogły zniknąć między wersjami)
    local d
    for d in "$PAYLOAD"/local/plasma/*/* "$PAYLOAD"/local/kwin/decorations/* "$PAYLOAD"/local/kwin/scripts/* "$PAYLOAD"/local/wallpapers/* \
             "$PAYLOAD"/local/icons/* "$PAYLOAD"/local/sounds/*; do
        [ -d "$d" ] || continue
        rm -rf "$DATA/${d#"$PAYLOAD"/local/}"
    done
    install_tree "$PAYLOAD/local" "$DATA"
    install_tree "$PAYLOAD/bin" "$BIN"
    chmod +x "$BIN"/xp-* 2>/dev/null
    sed -i "s|@BIN@|$BIN|g" "$DATA/applications/plasmaxp-toggle.desktop" "$DATA/applications/plasmaxp-variant.desktop" 2>/dev/null
    echo "$LANG_XP" > "$STATE/lang"
    # język napisów w pakietach QML
    while IFS= read -r -d '' f; do
        sed -i "s/^var lang = \".*\";/var lang = \"$LANG_XP\";/" "$f"
    done < <(find "$DATA/plasma" -path '*plasmaxp*' -name strings.js -print0 2>/dev/null)
    sort -u -o "$MANIFEST" "$MANIFEST"
    ok "$(wc -l < "$MANIFEST") plików"
}

# ------------------------------------------------- oryginalne zasoby Windows XP
install_xp_assets() {
    step "Oryginalne zasoby Windows XP: czcionki, ikony, kursory, dźwięki, tapety, grafiki"
    if ! python3 "$BIN/xp-assets"; then
        warn "nie udało się pobrać oryginałów - instaluję zastępcze czcionki"
        install_fonts
    fi
}

# ----------------------------------------------------------------- czcionki
extract_exe() {   # rozpakowuje archiwum CAB/EXE czcionek MS
    local exe="$1" out="$2"
    if have 7z; then
        7z e -y -o"$out" "$exe" '*.ttf' '*.TTF' >/dev/null 2>&1
    elif have cabextract; then
        cabextract -q -d "$out" -F '*.[tT][tT][fF]' "$exe" >/dev/null 2>&1
    else
        return 1
    fi
}

install_fonts() {
    step "Czcionki: Tahoma (projekt Wine) i Microsoft Core Fonts (Trebuchet MS, Verdana...)"
    local fdir="$DATA/fonts/plasma-xp" tmp
    mkdir -p "$fdir" "$CACHE/fonts"
    tmp="$(mktemp -d)"
    # Tahoma z Wine (LGPL) - z pakietu fonts-wine, bez instalowania go w systemie
    if [ ! -f "$fdir/tahoma.ttf" ]; then
        if (cd "$tmp" && apt-get download fonts-wine >/dev/null 2>&1); then
            dpkg-deb -x "$tmp"/fonts-wine_*.deb "$tmp/wine" && \
                cp "$tmp"/wine/usr/share/wine/fonts/tahoma*.ttf "$fdir/" && ok "Tahoma"
        else
            warn "nie udało się pobrać fonts-wine (Tahoma) - użyję zamiennika"
        fi
    else
        ok "Tahoma (już jest)"
    fi
    # Microsoft Core Fonts for the Web - pobierane od producenta przez SourceForge (licencja EULA MS)
    local f n=0
    for f in $COREFONTS; do
        if [ ! -s "$CACHE/fonts/$f.exe" ]; then
            curl -fsSL --retry 3 -o "$CACHE/fonts/$f.exe" "https://downloads.sourceforge.net/corefonts/$f.exe" || \
                { rm -f "$CACHE/fonts/$f.exe"; continue; }
        fi
        extract_exe "$CACHE/fonts/$f.exe" "$tmp/core" && n=$((n + 1))
    done
    if [ "$n" -gt 0 ] && ls "$tmp"/core/* >/dev/null 2>&1; then
        cp "$tmp"/core/*.[tT][tT][fF] "$fdir/" 2>/dev/null
        ok "Core Fonts: $n pakietów"
    else
        warn "nie udało się rozpakować Core Fonts (potrzebny 7z lub cabextract) - tytuły okien użyją zamiennika"
    fi
    rm -rf "$tmp"
    find "$fdir" -type f >> "$MANIFEST"
    fc-cache -f "$fdir" >/dev/null 2>&1
}

# ------------------------------------------------------------ ikony i GTK
fetch_github() {   # fetch_github <repo> <commit> <katalog-docelowy>
    local repo="$1" commit="$2" out="$3"
    local tgz="$CACHE/${repo//\//_}-$commit.tar.gz"
    if [ ! -s "$tgz" ]; then
        curl -fsSL --retry 3 -o "$tgz" "https://codeload.github.com/$repo/tar.gz/$commit" || { rm -f "$tgz"; return 1; }
    fi
    mkdir -p "$out"
    tar -xzf "$tgz" -C "$out" --strip-components=1
}

install_icons_gtk() {
    step "Ikony XP i motyw GTK (projekt B00merang)"
    mkdir -p "$CACHE"
    local icons="$DATA/icons/Windows-XP"
    if fetch_github B00merang-Artwork/Windows-XP "$ICONS_COMMIT" "$CACHE/icons-src"; then
        rm -rf "$icons"
        cp -r "$CACHE/icons-src" "$icons"
        rm -rf "$CACHE/icons-src"
        # brakujące ikony uzupełni Breeze
        sed -i '/^Inherits=/d' "$icons/index.theme"
        sed -i 's/^\[Icon Theme\]$/[Icon Theme]\nInherits=breeze,hicolor/' "$icons/index.theme"
        rm -f "$icons/.icon-theme.cache"
        echo "$icons" >> "$STATE/dirs"
        ok "ikony Windows XP"
    else
        warn "nie udało się pobrać ikon (brak internetu?) - zostaną ikony Breeze"
    fi
    local gtk="$DATA/themes/Windows XP Luna"
    if fetch_github B00merang-Project/Windows-XP "$GTK_COMMIT" "$CACHE/gtk-src"; then
        rm -rf "$gtk"
        mkdir -p "$DATA/themes"
        cp -r "$CACHE/gtk-src/Windows XP Luna" "$gtk"
        rm -rf "$CACHE/gtk-src"
        echo "$gtk" >> "$STATE/dirs"
        ok "motyw GTK Windows XP Luna"
    else
        warn "nie udało się pobrać motywu GTK"
    fi
    sort -u -o "$STATE/dirs" "$STATE/dirs"
}

# ------------------------------------------------------------- ustawienia
apply_settings() {
    step "Stosowanie ustawień (kolory, czcionki, okna, kursory, dźwięki)"
    local fontUI="Tahoma,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
    local fontSmall="Tahoma,7,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
    local fontTitle="Trebuchet MS,10,-1,5,700,0,0,0,0,0,0,0,0,0,0,1"
    local fontFixed="Courier New,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
    # świeżo skopiowane czcionki muszą być w pamięci fontconfig, inaczej fc-list ich nie zobaczy
    fc-cache -f "$DATA/fonts" >/dev/null 2>&1
    fc-list | grep -qi "tahoma" || { fontUI="Noto Sans,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"; fontSmall="Noto Sans,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"; }
    fc-list | grep -qi "trebuchet" || fontTitle="Noto Sans,10,-1,5,700,0,0,0,0,0,0,0,0,0,0,1"
    fc-list | grep -qi "courier new" || fontFixed="DejaVu Sans Mono,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"

    # wygląd i działanie (pakiet globalny) bez nadpisywania układu - układ ustawia powłoka XP
    kw kdeglobals KDE LookAndFeelPackage org.plasmaxp.luna.desktop
    kw kdeglobals KDE widgetStyle Breeze
    kw kdeglobals KDE SingleClick false
    kw kdeglobals KDE AnimationDurationFactor 0.5
    plasma-apply-colorscheme LunaXP >/dev/null 2>&1 || kw kdeglobals General ColorScheme LunaXP
    plasma-apply-desktoptheme LunaXP >/dev/null 2>&1 || kw plasmarc Theme name LunaXP
    kwn kdeglobals General font "$fontUI"
    kwn kdeglobals General menuFont "$fontUI"
    kwn kdeglobals General toolBarFont "$fontUI"
    kwn kdeglobals General smallestReadableFont "$fontSmall"
    kwn kdeglobals General fixed "$fontFixed"
    kwn kdeglobals WM activeFont "$fontTitle"
    kw kdeglobals General XftAntialias true
    kw kdeglobals General XftHintStyle hintfull
    kw kdeglobals General XftSubPixel rgb
    kwn kdeglobals Icons Theme Luna-XP

    # dekoracja okien Luna i zachowanie KWin
    kw kwinrc org.kde.kdecoration2 library org.kde.kwin.aurorae
    kw kwinrc org.kde.kdecoration2 theme kwin4_decoration_qml_luna
    kw kwinrc org.kde.kdecoration2 ButtonsOnLeft M
    kw kwinrc org.kde.kdecoration2 ButtonsOnRight IAX
    kw kwinrc org.kde.kdecoration2 BorderSize Normal
    kw kwinrc org.kde.kdecoration2 BorderSizeAuto false
    kw kwinrc Windows TitlebarDoubleClickCommand Maximize
    kw kwinrc WindowSwitcher LayoutName big_icons
    kw kwinrc Plugins blurEnabled false
    kw kwinrc Plugins contrastEnabled false
    kw kwinrc Plugins translucencyEnabled false
    kw kwinrc Plugins wobblywindowsEnabled false
    kw kwinrc Plugins magiclampEnabled false
    kw kwinrc Plugins squashEnabled true          # okno "zwija się" do paska jak w XP
    kw kwinrc Plugins slidingpopupsEnabled true   # menu wysuwa się jak w XP
    kw kwinrc Plugins scaleEnabled false
    kw kwinrc Plugins glideEnabled false
    kw kwinrc Plugins fadeEnabled false           # XP nie animował otwierania okien
    kw kwinrc Plugins shakecursorEnabled false
    kw kwinrc Plugins plasmaxp-minimizeallEnabled true   # Win+M / Win+Shift+M jak w XP
    kw kwinrc Effect-overview BorderActivate 9      # bez "gorącego rogu"
    kw kwinrc ElectricBorders TopLeft None

    # kursory
    if [ -d "$DATA/icons/XP-Cursors" ]; then
        if have plasma-apply-cursortheme; then
            plasma-apply-cursortheme XP-Cursors >/dev/null 2>&1 || kw kcminputrc Mouse cursorTheme XP-Cursors
        else
            kw kcminputrc Mouse cursorTheme XP-Cursors
        fi
        kw kcminputrc Mouse cursorSize 24
    fi

    # ekran powitalny "witaj"
    kw ksplashrc KSplash Engine KSplashQML
    kw ksplashrc KSplash Theme org.plasmaxp.luna.desktop

    # ekran blokady rysuje powłoka XP (ekran powitalny); tło zapasowe w kolorze XP
    kw kscreenlockerrc Greeter WallpaperPlugin org.kde.color
    kw kscreenlockerrc "Greeter][Wallpaper][org.kde.color][General" Color "90,126,220"

    # potwierdzanie wylogowania - okno "Wyłączanie komputera"
    kw ksmserverrc General confirmLogout true

    # dźwięki
    if [ -d "$DATA/sounds/WindowsXP" ]; then
        kw kdeglobals Sounds Theme WindowsXP
        kw kdeglobals Sounds Enable true
    fi

    # GTK (Firefox, GIMP...): motyw od następnego logowania - zmiana na żywo wysypuje działające
    # programy GTK. Ikony, kursory i czcionki GTK Plasma przenosi sama z ustawień KDE.
    if [ -d "$DATA/themes/Windows XP Luna" ]; then
        XP_TOGGLE_QUIET=1 "$BIN/xp-toggle" gtk-theme "Windows XP Luna" false
    fi

    # Dolphin jako Eksplorator Windows: pasek menu, pasek adresu do edycji, panel Miejsca
    kw dolphinrc General EditableUrl true
    kw dolphinrc General ShowFullPath true
    kw dolphinrc General ShowFullPathInTitlebar true
    kw dolphinrc General Version 202
    kw dolphinrc MainWindow MenuBar Enabled
    kw dolphinrc "MainWindow" ToolBarsMovable Disabled
    kw dolphinrc DetailsMode PreviewSize 16
    kw dolphinrc IconsMode PreviewSize 48

    # skróty jak w XP: Win otwiera menu Start, Win+R okno Uruchamianie
    # (Win+E, Win+D, Win+L i Ctrl+Alt+Del działają już domyślnie w Plasmie)
    kw kglobalshortcutsrc "services][plasmaxp-run.desktop" _launch "Meta+R"
    kw kwinrc ModifierOnlyShortcuts Meta "org.kde.plasmashell,/PlasmaShell,org.kde.PlasmaShell,activateLauncherMenu"

    ok "ustawienia zastosowane"
}

# ----------------------------------------------------------- pulpit i dźwięk
desktop_icons() {
    step "Ikony na pulpicie (Mój komputer, Moje dokumenty, Kosz...)"
    local desk docs
    desk="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
    docs="$(xdg-user-dir DOCUMENTS 2>/dev/null || echo "$HOME/Documents")"
    mkdir -p "$desk"
    local n_comp n_docs n_net n_trash
    if [ "$LANG_XP" = pl ]; then
        n_comp="Mój komputer"; n_docs="Moje dokumenty"; n_net="Moje miejsca sieciowe"; n_trash="Kosz"
    else
        n_comp="My Computer"; n_docs="My Documents"; n_net="My Network Places"; n_trash="Recycle Bin"
    fi
    write_link() {   # plik nazwa ikona url [ikona-gdy-pusty]
        cat > "$1" <<EOF
[Desktop Entry]
Type=Link
Name=$2
Icon=$3
URL=$4
EOF
        # Kosz: pełna albo pusta ikona zależnie od zawartości (KIO, kfileitem.cpp)
        [ -n "${5:-}" ] && echo "EmptyIcon=$5" >> "$1"
        echo "$1" >> "$STATE/desktop-icons"
    }
    : > "$STATE/desktop-icons.tmp"
    write_link "$desk/plasmaxp-mycomputer.desktop" "$n_comp" computer "file:///"
    write_link "$desk/plasmaxp-mydocuments.desktop" "$n_docs" folder-documents "file://$docs"
    write_link "$desk/plasmaxp-network.desktop" "$n_net" network-workgroup "remote:/"
    write_link "$desk/plasmaxp-trash.desktop" "$n_trash" user-trash-full "trash:/" user-trash
    sort -u -o "$STATE/desktop-icons" "$STATE/desktop-icons"
    rm -f "$STATE/desktop-icons.tmp"

    # skróty dla Win+R i Win+E
    mkdir -p "$DATA/applications"
    cat > "$DATA/applications/plasmaxp-run.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$( [ "$LANG_XP" = pl ] && echo "Uruchom..." || echo "Run...")
Icon=system-run
Exec=qdbus6 org.kde.krunner /App display
NoDisplay=true
X-KDE-Shortcuts=Meta+R
EOF
    echo "$DATA/applications/plasmaxp-run.desktop" >> "$MANIFEST"
    ok "gotowe"
}

sounds_autostart() {
    step "Autostart: kontrola wersji Plasmy, dźwięk uruchamiania i zamykania"
    mkdir -p "$CONF/autostart" "$CONF/plasma-workspace/shutdown"
    cat > "$CONF/autostart/plasmaxp-check.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Plasma XP check
Exec=$BIN/xp-check
X-KDE-autostart-phase=1
NoDisplay=true
EOF
    echo "$CONF/autostart/plasmaxp-check.desktop" >> "$MANIFEST"
    plasmashell --version 2>/dev/null | awk '{print $2}' | cut -d. -f1,2 > "$STATE/plasma-version"
    [ -d "$DATA/sounds/WindowsXP" ] || return 0
    cat > "$CONF/autostart/plasmaxp-startup-sound.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Plasma XP startup sound
Exec=$BIN/xp-sound desktop-login
X-KDE-autostart-phase=1
NoDisplay=true
EOF
    cat > "$CONF/plasma-workspace/shutdown/plasmaxp-logoff-sound.sh" <<EOF
#!/bin/sh
"$BIN/xp-sound" desktop-logout --wait
EOF
    chmod +x "$CONF/plasma-workspace/shutdown/plasmaxp-logoff-sound.sh"
    printf '%s\n' "$CONF/autostart/plasmaxp-startup-sound.desktop" "$CONF/plasma-workspace/shutdown/plasmaxp-logoff-sound.sh" >> "$MANIFEST"
    ok "gotowe"
}

user_face() {
    # obraz konta (menu Start, ekran powitalny) - tylko jeśli użytkownik nie ma własnego
    local pic="$DATA/plasma-xp/userpic.png"
    [ -f "$pic" ] || pic="$DATA/plasma-xp/user.png"
    if [ ! -e "$HOME/.face.icon" ] && [ ! -e "$HOME/.face" ] && [ -f "$pic" ]; then
        cp "$pic" "$HOME/.face.icon"
        echo "$HOME/.face.icon" >> "$MANIFEST"
    fi
}

# --------------------------------------------------------------- powłoka XP
activate_shell() {
    step "Przełączanie pulpitu na powłokę XP i przeładowanie"
    # osobny układ paneli (plasma-org.plasmaxp.desktop-appletsrc) - Twój dotychczasowy zostaje nietknięty
    local old
    old="$(kreadconfig6 --file plasmashellrc --group Shell --key ShellPackage)"
    [ -f "$STATE/previous-shell" ] || echo "${old:-}" > "$STATE/previous-shell"
    kw plasmashellrc Shell ShellPackage org.plasmaxp.desktop
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1
    qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.start >/dev/null 2>&1   # skrypt Win+M
    rebuild_sycoca
    if have systemctl && systemctl --user is-active --quiet plasma-plasmashell.service; then
        systemctl --user restart plasma-plasmashell.service
    else
        (kquitapp6 plasmashell >/dev/null 2>&1; sleep 1; setsid -f plasmashell >/dev/null 2>&1) || true
    fi
    sleep 4
    kwin_clear_ghosts
    if [ -f "$DATA/wallpapers/Windows XP/Bliss.jpg" ] && have plasma-apply-wallpaperimage; then
        sleep 2
        plasma-apply-wallpaperimage "$DATA/wallpapers/Windows XP/Bliss.jpg" >/dev/null 2>&1
    fi
    echo xp > "$STATE/mode"
    # ponowna instalacja: przywróć wybrany wcześniej wygląd (Zune / ciemne aplikacje)
    if [ -x "$BIN/xp-variant" ] && { [ "$(cat "$STATE/variant" 2>/dev/null || echo luna)" != luna ] \
            || [ "$(cat "$STATE/appmode" 2>/dev/null || echo light)" != light ]; }; then
        "$BIN/xp-variant" --apply >/dev/null
    fi
    ok "pulpit XP uruchomiony"
}

# KWin potrafi zostawić na ekranie "ducha" zamkniętego panelu po restarcie plasmashell -
# przeładowanie efektów animujących zamykanie okien usuwa takie pozostałości.
kwin_clear_ghosts() {
    local e loaded
    loaded="$(qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadedEffects 2>/dev/null)"
    for e in scale fade glide squash slidingpopups fadingpopups fullscreen maximize dialogparent frozenapp \
             windowaperture login logout sessionquit; do
        if grep -qx "$e" <<< "$loaded"; then
            qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect "$e" >/dev/null 2>&1
        fi
    done
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1
}

rebuild_sycoca() {
    have kbuildsycoca6 && kbuildsycoca6 >/dev/null 2>&1
}

# ----------------------------------------------------------- część systemowa
system_part() {
    step "Część systemowa (ekran logowania, ekran rozruchu) - wymaga hasła sudo"
    if ! ask "Zainstalować ekran logowania XP (SDDM zamiast Plasma Login) i ekran rozruchu XP (Plymouth)?" t; then
        warn "pominięto"
        return
    fi
    sudo -v || { warn "brak uprawnień sudo - pomijam"; return; }
    local pkgs=()
    have 7z || have cabextract || pkgs+=(p7zip-full)
    if [ "$EXTRA_APPS" = 1 ] && ask "Doinstalować odpowiedniki programów XP (Pasjans, Saper, Paint, Notatnik)?" t; then
        pkgs+=(kpat kmines kolourpaint kwrite)
    fi
    if [ ${#pkgs[@]} -gt 0 ]; then
        sudo apt-get install -y "${pkgs[@]}" || warn "nie wszystkie pakiety udało się zainstalować"
    fi
    sudo bash "$HERE/system/install-system.sh" "$PAYLOAD/system" "$DATA" "$USER" "$LANG_XP" || warn "część systemowa zakończyła się błędem"
}

finish() {
    step "Gotowe!"
    echo "    Wyloguj się i zaloguj ponownie, aby wszystko (czcionki okien, dźwięk startu,"
    echo "    ekran powitalny) zadziałało w pełni.  Odinstalowanie:  $HERE/uninstall.sh"
    echo "    Wyłączenie / włączenie XP bez odinstalowania:  menu programów → „Windows XP: włącz / wyłącz”"
    echo "    albo  $BIN/xp-toggle off  /  $BIN/xp-toggle on"
    echo "    Masz oryginalne XP?  $BIN/xp-import /ścieżka/do/WINDOWS  doda prawdziwe dźwięki i tapety."
}

main() {
    echo "${c_blue}Plasma XP${c_off} - Windows XP dla KDE Plasma 6"
    preflight
    if [ "$SYSTEM_ONLY" = 1 ]; then
        LANG_XP="${LANG_XP:-$(cat "$STATE/lang" 2>/dev/null || echo pl)}"
        system_part
        exit 0
    fi
    choose_language
    backup_configs
    # najpierw pakiety systemowe (7z do czcionek), potem reszta
    install_payload
    # instalacja przy wyłączonym XP: zapamiętaj obecny wygląd jako profil zwykłej Plasmy (xp-toggle off)
    if [ "$(kreadconfig6 --file plasmashellrc --group Shell --key ShellPackage)" != org.plasmaxp.desktop ]; then
        XP_TOGGLE_QUIET=1 "$BIN/xp-toggle" snapshot
    fi
    install_icons_gtk
    install_xp_assets
    apply_settings
    desktop_icons
    sounds_autostart
    user_face
    activate_shell
    [ "$DO_SYSTEM" = 1 ] && system_part
    finish
}

main "$@"
