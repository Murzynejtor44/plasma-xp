/*
    Ustawienia menu Start (odpowiednik "Dostosuj menu Start" z XP)
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Controls as QQC2

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

import "../code/strings.js" as Str

KCM.SimpleKCM {
    property alias cfg_frequentCount: programsCount.value
    property var cfg_favoriteApps: []

    function setPreferred(id, on) {
        const list = Array.from(cfg_favoriteApps).filter(f => f !== id);
        if (on) {
            // Internet zawsze pierwszy, Poczta e-mail zaraz po nim - jak w XP
            list.splice(id === "preferred://browser" ? 0 : (list[0] === "preferred://browser" ? 1 : 0), 0, id);
        }
        cfg_favoriteApps = list;
    }

    Kirigami.FormLayout {
        QQC2.SpinBox {
            id: programsCount
            Kirigami.FormData.label: Str.t("cfgProgramsCount")
            from: 0
            to: 30
        }
        QQC2.CheckBox {
            Kirigami.FormData.label: Str.t("cfgShowOnStart")
            text: Str.t("internet")
            checked: cfg_favoriteApps.includes("preferred://browser")
            onToggled: setPreferred("preferred://browser", checked)
        }
        QQC2.CheckBox {
            text: Str.t("email")
            checked: cfg_favoriteApps.includes("preferred://mail")
            onToggled: setPreferred("preferred://mail", checked)
        }
    }
}
