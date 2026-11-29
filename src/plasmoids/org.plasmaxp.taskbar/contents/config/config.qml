import QtQuick

import org.kde.plasma.configuration

import "../code/strings.js" as Str

ConfigModel {
    ConfigCategory {
        name: Str.t("cfgTaskbar")
        icon: "preferences-system-windows"
        source: "ConfigGeneral.qml"
    }
}
