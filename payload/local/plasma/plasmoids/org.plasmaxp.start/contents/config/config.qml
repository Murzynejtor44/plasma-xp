import QtQuick

import org.kde.plasma.configuration

import "../code/strings.js" as Str

ConfigModel {
    ConfigCategory {
        name: Str.t("cfgStartMenu")
        icon: "start-here-kde"
        source: "ConfigGeneral.qml"
    }
}
