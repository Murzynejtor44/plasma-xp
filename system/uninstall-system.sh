#!/usr/bin/env bash
# Plasma XP - usunięcie części systemowej (uruchamiane przez uninstall.sh z sudo)
# Test bez sudo: XP_ROOT=/jakiś/katalog uninstall-system.sh
set -uo pipefail
ROOT="${XP_ROOT:-}"
STATE="$ROOT/var/lib/plasma-xp"
as_root() { [ -z "$ROOT" ]; }
as_root && { [ "$(id -u)" -eq 0 ] || { echo "uruchom przez sudo"; exit 1; }; }
ok() { printf '    \e[1;32m✓\e[0m %s\n' "$*"; }

# ekran logowania: SDDM
rm -f "$ROOT/etc/sddm.conf.d/zz-plasma-xp.conf"
rm -rf "$ROOT/usr/share/sddm/themes/plasma-xp"

# menedżer logowania: powrót do zapamiętanego (domyślnie Plasma Login), jeśli nadal działa SDDM
DMLINK="$ROOT/etc/systemd/system/display-manager.service"
dm_unit() {
    local d
    for d in /usr/lib/systemd/system /lib/systemd/system; do
        [ -f "$d/$1.service" ] && { echo "$d/$1.service"; return 0; }
    done
    return 1
}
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
if [ -f "$STATE/display-manager-previous" ]; then
    cur="$(basename "$(readlink -f "$DMLINK" 2>/dev/null)" .service)"
    prev="$(cat "$STATE/display-manager-previous")"
    dm_unit "$prev" >/dev/null || prev=plasmalogin
    if [ "$cur" = sddm ] && [ "$prev" != sddm ]; then
        if set_dm "$prev"; then
            ok "menedżer logowania: $prev (zadziała po ponownym uruchomieniu komputera)"
        else
            echo "    ! nie udało się przywrócić menedżera logowania $prev"
        fi
    fi
fi

# ekran logowania: Plasma Login
rm -f "$ROOT/etc/plasmalogin.conf.d/zz-plasma-xp.conf"
rmdir "$ROOT/etc/plasmalogin.conf.d" 2>/dev/null
PLHOME="$(getent passwd plasmalogin | cut -d: -f6)"
if [ -n "$PLHOME" ] && [ -d "$STATE/plasmalogin-config" ]; then
    for f in kdeglobals plasmarc kcminputrc; do
        if [ -f "$STATE/plasmalogin-config/$f" ]; then
            cp -a "$STATE/plasmalogin-config/$f" "$ROOT$PLHOME/.config/$f"
        elif [ -f "$STATE/plasmalogin-config/$f.missing" ]; then
            rm -f "$ROOT$PLHOME/.config/$f"
        fi
    done
    rm -f "$ROOT$PLHOME/.config/kdedefaults/package"   # sesja logowania zastosuje poprzedni motyw
fi
ok "ekran logowania przywrócony"

# wygląd XP w /usr/local/share
if [ -f "$STATE/system-files" ]; then
    while IFS= read -r f; do
        case "$f" in /usr/local/share/*) rm -rf "$ROOT$f" ;; esac
    done < "$STATE/system-files"
fi

if as_root && [ -d /usr/share/plymouth/themes/plasma-xp ]; then
    update-alternatives --remove default.plymouth /usr/share/plymouth/themes/plasma-xp/plasma-xp.plymouth >/dev/null 2>&1
    prev="$(cat "$STATE/plymouth-previous" 2>/dev/null)"
    if [ -n "$prev" ] && [ -f "$prev" ]; then
        update-alternatives --set default.plymouth "$prev" >/dev/null 2>&1
    fi
    rm -rf /usr/share/plymouth/themes/plasma-xp
    echo "    … aktualizacja initramfs"
    update-initramfs -u >/dev/null 2>&1
    ok "ekran rozruchu przywrócony"
fi

if as_root && [ -f "$STATE/accountsservice-icon" ]; then
    u="$(cat "$STATE/accountsservice-icon")"
    rm -f "/var/lib/AccountsService/icons/$u"
    sed -i '/^Icon=\/var\/lib\/AccountsService\/icons\//d' "/var/lib/AccountsService/users/$u" 2>/dev/null
fi
rm -rf "$ROOT/usr/local/share/fonts/plasma-xp" "$ROOT/usr/share/icons/XP-Cursors"
as_root && fc-cache -f >/dev/null 2>&1
rm -rf "$STATE"
ok "czcionki, kursory i wygląd XP usunięte z systemu"
