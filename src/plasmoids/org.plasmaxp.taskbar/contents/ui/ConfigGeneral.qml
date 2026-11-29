/*
    Ustawienia paska zadań (odpowiednik karty "Pasek zadań" z XP)
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Controls as QQC2

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

import "../code/strings.js" as Str

KCM.SimpleKCM {
    property alias cfg_groupSimilar: groupSimilar.checked
    property alias cfg_onlyCurrentScreen: onlyCurrentScreen.checked
    property alias cfg_maxButtonWidth: buttonWidth.value

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: groupSimilar
            Kirigami.FormData.label: Str.t("cfgTaskbar") + ":"
            text: Str.t("cfgGroup")
        }
        QQC2.CheckBox {
            id: onlyCurrentScreen
            text: Str.t("cfgOnlyScreen")
        }
        QQC2.SpinBox {
            id: buttonWidth
            Kirigami.FormData.label: Str.t("cfgButtonWidth")
            from: 60
            to: 300
            stepSize: 10
        }
    }
}
