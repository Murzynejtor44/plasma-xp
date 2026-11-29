#!/usr/bin/env bash
# Plasma XP - część systemowa (uruchamiana przez install.sh z sudo).
#   install-system.sh <payload/system> <~/.local/share użytkownika> <użytkownik> <język>
# Test bez sudo: XP_ROOT=/jakiś/katalog install-system.sh ... - wszystko trafia pod ten katalog.
set -uo pipefail
SRC="$1"; UDATA="$2"; USERNAME="$3"; LANG_XP="${4:-pl}"
ROOT="${XP_ROOT:-}"
STATE="$ROOT/var/lib/plasma-xp"
SHARE="$ROOT/usr/local/share"
ok()   { printf '    \e[1;32m✓\e[0m %s\n' "$*"; }
warn() { printf '    \e[1;33m!\e[0m %s\n' "$*"; }
as_root() { [ -z "$ROOT" ]; }   # prawdziwa instalacja (nie test do katalogu)

as_root && { [ "$(id -u)" -eq 0 ] || { echo "uruchom przez sudo"; exit 1; }; }
mkdir -p "$STATE"
UHOME="$(getent passwd "$USERNAME" | cut -d: -f6)"
UCONF="$UHOME/.config"

# kopiuje katalog/plik do lokalizacji systemowej i zapamiętuje go do odinstalowania
install_copy() {   # install_copy <źródło> <cel>
    [ -e "$1" ] || return 1
    rm -rf "$2"
    mkdir -p "$(dirname "$2")"
    cp -a "$1" "$2"
    chmod -R u+rwX,go+rX,go-w "$2"
    as_root && chown -R root:root "$2"   # pliki systemowe nie mogą należeć do użytkownika
    grep -qxF "${2#"$ROOT"}" "$STATE/system-files" 2>/dev/null || echo "${2#"$ROOT"}" >> "$STATE/system-files"
}

# czcionki i kursory (ekran logowania działa jako osobny użytkownik i nie widzi ~/.local)
if [ -d "$UDATA/fonts/plasma-xp" ]; then
    mkdir -p "$SHARE/fonts/plasma-xp"
    cp -f "$UDATA"/fonts/plasma-xp/* "$SHARE/fonts/plasma-xp/"
    as_root && chown -R root:root /usr/local/share/fonts/plasma-xp && chmod 644 /usr/local/share/fonts/plasma-xp/*
    as_root && fc-cache -f /usr/local/share/fonts/plasma-xp >/dev/null 2>&1
    ok "czcionki systemowe"
fi
if [ -d "$UDATA/icons/XP-Cursors" ]; then
    mkdir -p "$ROOT/usr/share/icons"
    rm -rf "$ROOT/usr/share/icons/XP-Cursors"
    cp -a "$UDATA/icons/XP-Cursors" "$ROOT/usr/share/icons/XP-Cursors"
    as_root && chown -R root:root /usr/share/icons/XP-Cursors
    ok "kursory systemowe"
fi

# wygląd XP dostępny dla ekranu logowania: motyw globalny, styl Plasmy, kolory, ikony, tło
install_copy "$UDATA/plasma/look-and-feel/org.plasmaxp.luna.desktop" "$SHARE/plasma/look-and-feel/org.plasmaxp.luna.desktop"
install_copy "$UDATA/plasma/desktoptheme/LunaXP" "$SHARE/plasma/desktoptheme/LunaXP"
install_copy "$UDATA/color-schemes/LunaXP.colors" "$SHARE/color-schemes/LunaXP.colors"
install_copy "$UDATA/icons/Luna-XP" "$SHARE/icons/Luna-XP"
install_copy "$UDATA/icons/Windows-XP" "$SHARE/icons/Windows-XP"
install_copy "$UDATA/plasma/wallpapers/org.plasmaxp.welcome" "$SHARE/plasma/wallpapers/org.plasmaxp.welcome" \
    && sed -i "s/^var lang = \".*\";/var lang = \"$LANG_XP\";/" "$SHARE/plasma/wallpapers/org.plasmaxp.welcome/contents/code/strings.js"
ok "wygląd XP dla ekranu logowania (/usr/local/share)"

# ---------------------------------------------------------------- ekran logowania
DMLINK="$ROOT/etc/systemd/system/display-manager.service"
DM="$(basename "$(readlink -f "$DMLINK" 2>/dev/null)" .service)"

# plik jednostki systemd menedżera logowania (pliki pakietów, więc zawsze z prawdziwego systemu)
dm_unit() {
    local d
    for d in /usr/lib/systemd/system /lib/systemd/system; do
        [ -f "$d/$1.service" ] && { echo "$d/$1.service"; return 0; }
    done
    return 1
}
# to samo co "systemctl enable --force <dm>" (Alias=display-manager.service) i dpkg-reconfigure;
# działa dopiero po ponownym uruchomieniu komputera - bieżąca sesja zostaje nietknięta
set_dm() {
    local unit
    unit="$(dm_unit "$1")" || return 1
    mkdir -p "$ROOT/etc/X11" "$ROOT/etc/systemd/system"
    echo "/usr/bin/$1" > "$ROOT/etc/X11/default-display-manager"
    ln -sfn "$unit" "$DMLINK"
    if as_root; then
        echo "$1 shared/default-x-display-manager select $1" | debconf-set-selections 2>/dev/null
        systemctl daemon-reload
    fi
}

# Plasma Login: tło i wygląd XP (zostaje XP także po ręcznym powrocie do Plasma Login)
PLHOME="$(getent passwd plasmalogin | cut -d: -f6)"
if [ -n "$PLHOME" ]; then
    # Plasma Login (KDE neon, Plasma 6.6+): układ ekranu jest stały, ale tło to dowolna wtyczka
    # tapety, a wygląd sesji logowania bierze się z ustawień użytkownika "plasmalogin"
    # (to samo robi przycisk "Zastosuj ustawienia Plasmy" w Ustawieniach -> Ekran logowania).
    mkdir -p "$ROOT/etc/plasmalogin.conf.d"
    cat > "$ROOT/etc/plasmalogin.conf.d/zz-plasma-xp.conf" <<CONF
# Plasma XP - tło ekranu powitalnego Windows XP (usuń ten plik, aby wrócić do poprzedniego).
# Ustawienia z /etc/plasmalogin.conf (Ustawienia systemowe -> Ekran logowania) mają pierwszeństwo.
[Greeter]
WallpaperPluginId=org.plasmaxp.welcome
ShowClock=false
CONF
    mkdir -p "$ROOT$PLHOME/.config" "$STATE/plasmalogin-config"
    for f in kdeglobals plasmarc kcminputrc; do
        # kopia poprzedniej wersji (tylko przy pierwszej instalacji)
        if [ ! -e "$STATE/plasmalogin-config/$f" ] && [ ! -e "$STATE/plasmalogin-config/$f.missing" ]; then
            if [ -f "$ROOT$PLHOME/.config/$f" ]; then
                cp -a "$ROOT$PLHOME/.config/$f" "$STATE/plasmalogin-config/$f"
            else
                : > "$STATE/plasmalogin-config/$f.missing"
            fi
        fi
        [ -f "$UCONF/$f" ] && cp "$UCONF/$f" "$ROOT$PLHOME/.config/$f"
    done
    # "package" różny od motywu w kdeglobals = sesja logowania zastosuje motyw XP od nowa
    rm -f "$ROOT$PLHOME/.config/kdedefaults/package"
    if as_root; then
        chown -R plasmalogin:plasmalogin "$PLHOME/.config"
        chmod 644 "$PLHOME"/.config/{kdeglobals,plasmarc,kcminputrc} 2>/dev/null
    fi
    ok "wygląd XP dla Plasma Login (tło powitalne, kolory, kursory, czcionki)"
fi

# SDDM: pełny ekran powitalny XP (Plasma Login nie pozwala zmienić układu ekranu)
THEME="$ROOT/usr/share/sddm/themes/plasma-xp"
if command -v sddm >/dev/null && dm_unit sddm >/dev/null && [ -d "$SRC/sddm/themes/plasma-xp" ]; then
    rm -rf "$THEME"
    mkdir -p "$(dirname "$THEME")"
    cp -a "$SRC/sddm/themes/plasma-xp" "$THEME"
    sed -i "s/^var lang = \".*\";/var lang = \"$LANG_XP\";/" "$THEME/strings.js"
    if [ -d "$UDATA/plasma-xp/res/logon" ]; then
        mkdir -p "$THEME/images/xp"
        cp -f "$UDATA"/plasma-xp/res/logon/*.png "$UDATA"/plasma-xp/res/gina/*.png "$THEME/images/xp/"
    else
        warn "brak oryginalnych grafik ekranu powitalnego (uruchom xp-assets) - ekran logowania będzie uproszczony"
    fi
    chmod -R u+rwX,go+rX,go-w "$THEME"
    as_root && chown -R root:root "$THEME"
    mkdir -p "$ROOT/etc/sddm.conf.d"
    cat > "$ROOT/etc/sddm.conf.d/zz-plasma-xp.conf" <<CONF
# Plasma XP - ekran logowania w stylu Windows XP (usuń ten plik, aby wrócić do poprzedniego).
# Nazwa zaczyna się od "zz", więc wygrywa z kde_settings.conf (Ustawienia -> Ekran logowania SDDM).
[Theme]
Current=plasma-xp
CursorTheme=XP-Cursors
CursorSize=32
Font=Tahoma,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
CONF
    chmod 644 "$ROOT/etc/sddm.conf.d/zz-plasma-xp.conf"
    as_root && chown root:root "$ROOT/etc/sddm.conf.d/zz-plasma-xp.conf"
    ok "motyw ekranu powitalnego XP dla SDDM"

    if [ "$DM" != sddm ]; then
        # poprzedni menedżer zapamiętany tylko raz - ponowna instalacja go nie nadpisze
        [ -f "$STATE/display-manager-previous" ] || echo "${DM:-plasmalogin}" > "$STATE/display-manager-previous"
        if set_dm sddm; then
            ok "menedżer logowania: SDDM zamiast ${DM:-nieznanego} (zadziała po ponownym uruchomieniu komputera)"
        else
            warn "nie udało się przełączyć menedżera logowania na SDDM"
        fi
    else
        ok "menedżer logowania: SDDM (bez zmian)"
    fi
elif [ -n "$PLHOME" ]; then
    warn "brak SDDM (sudo apt install sddm) - zostaje Plasma Login z tłem XP"
else
    warn "nieznany menedżer logowania (${DM:-brak}) - pomijam ekran logowania"
fi

# obraz konta widoczny na ekranie logowania (AccountsService), jeśli użytkownik go nie ma
AS="$ROOT/var/lib/AccountsService"
if as_root && [ -d "$AS" ] && [ ! -e "$AS/icons/$USERNAME" ] && [ -f "$UDATA/plasma-xp/userpic.png" ]; then
    mkdir -p "$AS/icons" "$AS/users"
    cp "$UDATA/plasma-xp/userpic.png" "$AS/icons/$USERNAME"
    chmod 644 "$AS/icons/$USERNAME"
    if [ -f "$AS/users/$USERNAME" ] && grep -q '^Icon=' "$AS/users/$USERNAME"; then
        sed -i "s|^Icon=.*|Icon=/var/lib/AccountsService/icons/$USERNAME|" "$AS/users/$USERNAME"
    elif [ -f "$AS/users/$USERNAME" ]; then
        printf 'Icon=%s\n' "/var/lib/AccountsService/icons/$USERNAME" >> "$AS/users/$USERNAME"
    else
        printf '[User]\nIcon=%s\n' "/var/lib/AccountsService/icons/$USERNAME" > "$AS/users/$USERNAME"
    fi
    echo "$USERNAME" > "$STATE/accountsservice-icon"
    ok "obraz konta"
fi

# ---------------------------------------------------------------- Plymouth
BOOT="$UDATA/plasma-xp/res/bootvid"   # oryginalny ekran startowy XP (xp-assets)
if as_root && [ -f "$BOOT/plasma-xp.script" ] && command -v update-alternatives >/dev/null && [ -d /usr/share/plymouth/themes ]; then
    if [ ! -f "$STATE/plymouth-previous" ]; then
        readlink -f /usr/share/plymouth/themes/default.plymouth > "$STATE/plymouth-previous" 2>/dev/null || true
    fi
    rm -rf /usr/share/plymouth/themes/plasma-xp
    mkdir -p /usr/share/plymouth/themes/plasma-xp
    cp -f "$BOOT"/*.png "$BOOT/plasma-xp.script" /usr/share/plymouth/themes/plasma-xp/
    cat > /usr/share/plymouth/themes/plasma-xp/plasma-xp.plymouth <<PLY
[Plymouth Theme]
Name=Plasma XP
Description=Ekran startowy Windows XP
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/plasma-xp
ScriptFile=/usr/share/plymouth/themes/plasma-xp/plasma-xp.script
PLY
    update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
        /usr/share/plymouth/themes/plasma-xp/plasma-xp.plymouth 300 >/dev/null
    update-alternatives --set default.plymouth /usr/share/plymouth/themes/plasma-xp/plasma-xp.plymouth >/dev/null
    echo "    … aktualizacja initramfs (to potrwa chwilę)"
    if update-initramfs -u >/dev/null 2>&1; then
        ok "ekran rozruchu XP (Plymouth)"
    else
        warn "update-initramfs zakończył się błędem - ekran rozruchu może się nie zmienić"
    fi
    if [ -f /etc/default/grub ] && ! grep -q '^GRUB_CMDLINE_LINUX_DEFAULT=.*splash' /etc/default/grub; then
        warn "w /etc/default/grub brakuje opcji 'splash' - bez niej ekran rozruchu nie będzie widoczny"
    fi
elif as_root; then
    warn "brak Plymouth albo oryginalnego ekranu startowego - pomijam ekran rozruchu"
fi
exit 0
